#!/usr/bin/env python3
"""
Self-similar solution of round turbulent jets.

Python translation of ``JFM_Combined_SB.m`` (developed by Sreetam Bhaduri).

Contents
--------
1.  Parameters for the steady (free) jet and the decelerating jet.
2.  Explicit-Euler marching of the self-similar ODE system in ``eta``.
3.  A sweep over C_A in [1, 4] (vectorised across cases).
4.  Derived flow quantities, far-field asymptote fit, M/Q estimation.
5.  All validation / sweep / contour figures.

Requirements
------------
numpy, scipy, matplotlib, openpyxl

Usage
-----
    python jfm_combined_sb.py                       # run everything, show figures
    python jfm_combined_sb.py --data-dir ./data     # where the .xlsx files live
    python jfm_combined_sb.py --skip-validation     # solver + sweep only, no Excel
    python jfm_combined_sb.py --save-dir ./figs --no-show
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import numpy as np
import matplotlib.pyplot as plt
from matplotlib.cm import ScalarMappable
from matplotlib.colors import LinearSegmentedColormap, Normalize
from scipy.integrate import cumulative_trapezoid
from scipy.interpolate import PchipInterpolator

try:  # numpy >= 2.0
    _trapz = np.trapezoid
except AttributeError:  # pragma: no cover - older numpy
    _trapz = np.trapz


# =============================================================================
# Definitions
# =============================================================================

R_MIN = 1e-5
DETA = 1e-5

# --- Steady jet --------------------------------------------------------------
ETA_MAX_FJ = 0.3        # Nguyen and Oberlack (2024)
Z_FJ = 16.0             # chosen such that (z - z0) = 1
Z0_FJ = 15.0            # Nguyen and Oberlack (2024)
R_MAX_FJ = ETA_MAX_FJ * (Z_FJ - Z0_FJ)
ETA_MIN_FJ = R_MIN / (Z_FJ - Z0_FJ)

C_M = 0.022             # Pope (2000)
B = 6.2                 # Hussein et al. (1994)
RE_J = 3500.0           # Nguyen and Oberlack (2024)
RE_C = B * RE_J         # Hussein et al. (1994)

# --- Decelerating jet --------------------------------------------------------
ETA_MAX_DJ = 0.3        # Shin et al. (2017)
Z_DJ = 3.3              # chosen such that (z - z0) = 1
Z0_DJ = 2.3             # Shin et al. (2017)
R_MAX_DJ = ETA_MAX_DJ * (Z_DJ - Z0_DJ)
ETA_MIN_DJ = R_MIN / (Z_DJ - Z0_DJ)

C_A = 2.02              # satisfies the admissibility limit; Shin et al. (2017): 2.17
C_A_MIN = 1.0
C_A_MAX = 4.0
C_A_STEP = 0.01

NEGATIVE_TOLERANCE = 1e-8

# Number of eta samples drawn when plotting the sweep.  MATLAB happily renders
# 301 lines x ~30001 points; matplotlib does not.  Sub-sampling the *plotted*
# points (not the solution) keeps the figures identical to the eye.
PLOT_STRIDE = 25

# Colour definitions for the validation data sets
C_CATER = np.array([86, 180, 233]) / 255.0      # sky blue
C_SHIN = np.array([213, 94, 0]) / 255.0         # vermilion
C_SOLUTION = np.array([0.0, 0.0, 0.0])          # black
C_BOREE = np.array([204, 121, 167]) / 255.0     # reddish purple
C_BREMHORST = np.array([0, 158, 115]) / 255.0   # bluish green


# =============================================================================
# Small MATLAB-compatibility helpers
# =============================================================================

def cumtrapz(x, y):
    """MATLAB ``cumtrapz(x, y)``: cumulative trapezoidal integral, leading 0."""
    return cumulative_trapezoid(np.asarray(y), np.asarray(x), initial=0.0)


def interp1_pchip(x, y, xi, fill_value=0.0):
    """MATLAB ``interp1(x, y, xi, 'pchip', extrap)`` with a constant extrap."""
    interpolator = PchipInterpolator(np.asarray(x), np.asarray(y), extrapolate=False)
    out = interpolator(np.asarray(xi, dtype=float))
    return np.where(np.isfinite(out), out, fill_value)


def interp1_linear(x, y, xi):
    """MATLAB ``interp1(x, y, xi, 'linear')``: NaN outside the data range."""
    x = np.asarray(x, dtype=float)
    y = np.asarray(y, dtype=float)
    order = np.argsort(x)
    x, y = x[order], y[order]
    out = np.interp(np.asarray(xi, dtype=float), x, y)
    return np.where((xi < x[0]) | (xi > x[-1]), np.nan, out)


def viridis_white(n=256, white_fraction=0.25):
    """Stand-in for the custom MATLAB ``viridis_white`` colormap.

    Viridis with the low end faded to white, so that zero-valued regions of a
    contour plot render as blank paper rather than dark blue.
    """
    base = plt.get_cmap("viridis")(np.linspace(0.0, 1.0, n))
    blend = np.clip(np.linspace(0.0, 1.0, n) / white_fraction, 0.0, 1.0)[:, None]
    colors = blend * base + (1.0 - blend) * np.ones((n, 4))
    colors[:, 3] = 1.0
    return LinearSegmentedColormap.from_list("viridis_white", colors)


def _progress(done, total, prefix="", width=32, stream=sys.stderr):
    """Replacement for the MATLAB ``waitbar``."""
    frac = 0.0 if total == 0 else min(done / total, 1.0)
    filled = int(width * frac)
    stream.write(f"\r{prefix}[{'#' * filled}{'.' * (width - filled)}] {100 * frac:5.1f}%")
    if done >= total:
        stream.write("\n")
    stream.flush()


# =============================================================================
# Excel input (replaces xlsread)
# =============================================================================

class ExcelReader:
    """Reads A1-style ranges by 1-based sheet index, like ``xlsread``."""

    def __init__(self, directory="."):
        self.directory = Path(directory)
        self._books = {}

    def _workbook(self, filename):
        if filename not in self._books:
            from openpyxl import load_workbook

            path = self.directory / filename
            if not path.is_file():
                raise FileNotFoundError(
                    f"Could not find '{path}'. Point --data-dir at the folder holding "
                    "Validation_data.xlsx and C_A.xlsx, or pass --skip-validation."
                )
            self._books[filename] = load_workbook(path, data_only=True)
        return self._books[filename]

    def read(self, filename, sheet_index, cell_range):
        """``xlsread(filename, sheet_index, cell_range)`` -> 1-D float array.

        ``sheet_index`` is 1-based and follows workbook tab order, as in MATLAB.
        Non-numeric / empty cells become NaN.
        """
        worksheets = self._workbook(filename).worksheets
        if not 1 <= sheet_index <= len(worksheets):
            raise IndexError(
                f"{filename} has {len(worksheets)} sheets; sheet {sheet_index} requested."
            )
        cells = worksheets[sheet_index - 1][cell_range]
        values = [[_as_float(cell.value) for cell in row] for row in cells]
        array = np.array(values, dtype=float)
        return array.ravel() if 1 in array.shape else array


def _as_float(value):
    try:
        return float(value)
    except (TypeError, ValueError):
        return np.nan


def load_validation_data(reader):
    """All of the xlsread calls from the original script, in one dict."""
    validation = "Validation_data.xlsx"
    ca_file = "C_A.xlsx"
    data = {}

    # --- DNS data Shin -------------------------------------------------------
    data["eta_uc_dns_shin"] = reader.read(validation, 17, "A2:A21")
    data["uc_dns_shin"] = reader.read(validation, 17, "B2:B21")
    data["eta_ur_dns_shin"] = reader.read(validation, 15, "T2:T34")
    data["ur_dns_shin"] = reader.read(validation, 15, "U2:U34")
    data["eta_upxupr_dns_shin"] = reader.read(validation, 11, "A2:A26")
    data["upxupr_dns_shin"] = reader.read(validation, 11, "B2:B26")

    # --- DNS data Cater ------------------------------------------------------
    data["eta_uc_dns_cater"] = reader.read(validation, 43, "A2:A21")
    data["uc_dns_cater"] = reader.read(validation, 43, "B2:B21")
    data["eta_upxupx_dns_cater"] = reader.read(validation, 44, "A2:A21")
    data["upxupx_dns_cater"] = reader.read(validation, 44, "B2:B21")
    data["eta_upxupr_dns_cater"] = reader.read(validation, 45, "A2:A21")
    data["upxupr_dns_cater"] = reader.read(validation, 45, "B2:B21")

    # --- C_A data Shin -------------------------------------------------------
    # Loaded and averaged in the MATLAB script but never plotted, so a missing
    # C_A.xlsx is only a warning.
    try:
        t_tau = np.column_stack([reader.read(ca_file, s, "A2:A21") for s in range(1, 10)])
        inv_c_a = np.column_stack([reader.read(ca_file, s, "B2:B21") for s in range(1, 10)])
        data["t_tau"] = t_tau
        data["invC_A"] = inv_c_a
        data["t_tauv"] = t_tau.mean(axis=1)      # replaces the averaging for-loop
        data["invC_Av"] = inv_c_a.mean(axis=1)
    except FileNotFoundError:
        print(f"Note: {ca_file} not found; skipping the time-constant averages "
              "(nothing downstream uses them).", file=sys.stderr)

    # --- Shin uncertainty ----------------------------------------------------
    data["eta_uc_dns_shin_high"] = reader.read(validation, 17, "F2:F33")
    data["uc_dns_shin_high"] = reader.read(validation, 17, "G2:G33")
    data["eta_uc_dns_shin_low"] = reader.read(validation, 17, "L2:L33")
    data["uc_dns_shin_low"] = reader.read(validation, 17, "M2:M33")
    data["eta_ur_dns_shin_high"] = reader.read(validation, 15, "P2:P34")
    data["ur_dns_shin_high"] = reader.read(validation, 15, "Q2:Q34")
    data["eta_ur_dns_shin_low"] = reader.read(validation, 15, "L2:L33")
    data["ur_dns_shin_low"] = reader.read(validation, 15, "M2:M33")
    data["eta_upxupr_dns_shin_high"] = reader.read(validation, 11, "H2:H34")
    data["upxupr_dns_shin_high"] = reader.read(validation, 11, "I2:I34")
    data["eta_upxupr_dns_shin_low"] = reader.read(validation, 11, "N2:N34")
    data["upxupr_dns_shin_low"] = reader.read(validation, 11, "O2:O34")

    # --- DNS data Boree ------------------------------------------------------
    data["eta_uc_dns_boree"] = reader.read(validation, 39, "A2:A20")
    data["uc_dns_boree"] = reader.read(validation, 39, "B2:B20")

    # --- DNS data Bremhorst --------------------------------------------------
    data["eta_uc_dns_bremhorst"] = reader.read(validation, 40, "A2:A23") * 0.1125
    data["uc_dns_bremhorst"] = reader.read(validation, 40, "B2:B23")
    data["eta_upxupr_dns_bremhorst"] = reader.read(validation, 42, "A2:A19") * 0.1125
    data["upxupr_dns_bremhorst"] = reader.read(validation, 42, "B2:B19")

    return data


# =============================================================================
# Integration
# =============================================================================

def _euler_step_count(eta_min, eta_max, deta):
    """Iterations performed by ``while eta(i) < eta_max``; arrays get n + 1 entries.

    The eta values are accumulated (``eta + deta``) rather than taken from
    linspace, so the floating-point walk matches the MATLAB loop exactly.
    """
    n = 0
    eta = eta_min
    while eta < eta_max:
        eta += deta
        n += 1
    return n


def integrate_steady_jet(eta_min=ETA_MIN_FJ, eta_max=ETA_MAX_FJ, deta=DETA,
                         c_m=C_M, re_c=RE_C):
    """Steady (free) jet: explicit Euler march of F, F', F'', F'''."""
    n = _euler_step_count(eta_min, eta_max, deta)

    eta = np.empty(n + 1)
    F = np.empty(n + 1)
    Fp = np.empty(n + 1)
    Fpp = np.empty(n + 1)
    Fppp = np.empty(n + 1)
    S = np.empty(n)

    # Boundary / initial conditions
    eta[0] = eta_min
    F[0] = 0.5 * eta_min ** 2
    Fp[0] = eta_min
    Fpp[0] = 1.0
    Fppp[0] = 0.0

    for i in range(n):
        F[i + 1] = F[i] + deta * Fp[i]
        Fp[i + 1] = Fp[i] + deta * Fpp[i]
        Fpp[i + 1] = Fpp[i] + deta * Fppp[i]
        eta[i + 1] = eta[i] + deta
        s = Fpp[i] / eta[i] - Fp[i] / eta[i] ** 2
        S[i] = s
        Fppp[i + 1] = (
            (F[i] * Fp[i] / eta[i] ** 2)
            - (Fp[i] ** 2 / eta[i])
            - (F[i] * Fpp[i] / eta[i])
            + (3.0 * c_m ** 2 * abs(s) * s)
            + (s / re_c)
        ) / ((1.0 / re_c) + 2.0 * c_m ** 2 * abs(s))

    return {"eta": eta, "F": F, "Fp": Fp, "Fpp": Fpp, "Fppp": Fppp, "S": S}


def integrate_decelerating_jet(c_a=C_A, eta_min=ETA_MIN_DJ, eta_max=ETA_MAX_DJ,
                               deta=DETA, c_m=C_M, floor=R_MIN):
    """Decelerating jet: explicit Euler march for a single value of C_A."""
    n = _euler_step_count(eta_min, eta_max, deta)

    eta = np.empty(n + 1)
    F = np.empty(n + 1)
    Fp = np.empty(n + 1)
    Fpp = np.empty(n + 1)
    Fppp = np.empty(n + 1)
    S = np.empty(n)

    eta[0] = eta_min
    F[0] = 0.5 * eta_min ** 2
    Fp[0] = eta_min
    Fpp[0] = 1.0
    Fppp[0] = 0.0

    for i in range(n):
        F[i + 1] = F[i] + deta * Fp[i]
        Fp[i + 1] = Fp[i] + deta * Fpp[i]
        Fpp[i + 1] = Fpp[i] + deta * Fppp[i]
        eta[i + 1] = eta[i] + deta
        s = Fpp[i] / eta[i] - Fp[i] / eta[i] ** 2
        S[i] = s
        Fppp[i + 1] = (
            (3.0 * F[i] * Fp[i] / eta[i] ** 2)
            + (Fp[i] ** 2 / eta[i])
            - (3.0 * F[i] * Fpp[i] / eta[i])
            - (c_a * Fp[i])
            + (3.0 * c_m ** 2 * abs(s) * s)
        ) / max(2.0 * c_m ** 2 * abs(s), floor)

    return {"eta": eta, "F": F, "Fp": Fp, "Fpp": Fpp, "Fppp": Fppp, "S": S}


def integrate_decelerating_sweep(c_a_values, eta_min=ETA_MIN_DJ, eta_max=ETA_MAX_DJ,
                                 deta=DETA, c_m=C_M, floor=R_MIN, progress=True):
    """Decelerating jet for every C_A in ``c_a_values``.

    Every case walks the same eta grid, so the cases are marched together as
    numpy rows instead of one Python loop per case (the MATLAB code loops).
    Arrays are (n_steps + 1, n_cases), matching the MATLAB layout.
    """
    c_a_values = np.asarray(c_a_values, dtype=float)
    n = _euler_step_count(eta_min, eta_max, deta)
    m = c_a_values.size

    eta = np.empty((n + 1, m))
    F = np.empty((n + 1, m))
    Fp = np.empty((n + 1, m))
    Fpp = np.empty((n + 1, m))
    Fppp = np.empty((n + 1, m))
    S = np.empty((n, m))

    eta[0, :] = eta_min
    F[0, :] = 0.5 * eta_min ** 2
    Fp[0, :] = eta_min
    Fpp[0, :] = 1.0
    Fppp[0, :] = 0.0

    update_every = max(1, n // 100)
    for i in range(n):
        eta_i, F_i, Fp_i, Fpp_i = eta[i], F[i], Fp[i], Fpp[i]

        F[i + 1] = F_i + deta * Fp_i
        Fp[i + 1] = Fp_i + deta * Fpp_i
        Fpp[i + 1] = Fpp_i + deta * Fppp[i]
        eta[i + 1] = eta_i + deta

        s = Fpp_i / eta_i - Fp_i / eta_i ** 2
        S[i] = s
        Fppp[i + 1] = (
            (3.0 * F_i * Fp_i / eta_i ** 2)
            + (Fp_i ** 2 / eta_i)
            - (3.0 * F_i * Fpp_i / eta_i)
            - (c_a_values * Fp_i)
            + (3.0 * c_m ** 2 * np.abs(s) * s)
        ) / np.maximum(2.0 * c_m ** 2 * np.abs(s), floor)

        if progress and (i + 1) % update_every == 0:
            _progress(i + 1, n, prefix="Decelerating jet sweep ")

    if progress:
        _progress(n, n, prefix="Decelerating jet sweep ")

    return {"eta": eta, "F": F, "Fp": Fp, "Fpp": Fpp, "Fppp": Fppp, "S": S,
            "C_A": c_a_values}


# =============================================================================
# Flow parameters
# =============================================================================

def steady_jet_quantities(sol, c_m=C_M):
    eta, F, Fp, Fpp = sol["eta"], sol["F"], sol["Fp"], sol["Fpp"]
    shear = Fpp / eta - Fp / eta ** 2
    return {
        "u_U": Fp / eta,
        "v_U": Fp - F / eta,
        "upvp_U2": -c_m ** 2 * np.abs(shear) * shear,
    }


def decelerating_jet_quantities(sol, c_m=C_M):
    eta, F, Fp, Fpp = sol["eta"], sol["F"], sol["Fp"], sol["Fpp"]
    shear = Fpp / eta - Fp / eta ** 2
    return {
        "u_U": Fp / eta,
        "v_U": Fp - 3.0 * F / eta,
        "upvp_U2": -c_m ** 2 * np.abs(shear) * shear,
    }


def sweep_quantities(sweep, c_m=C_M):
    """Derived fields plus the three energy-transport integrals, per case."""
    eta, F, Fp, Fpp = sweep["eta"], sweep["F"], sweep["Fp"], sweep["Fpp"]
    c_a_values = sweep["C_A"]

    u_U = Fp / eta
    v_U = Fp - 3.0 * F / eta
    shear = Fpp / eta - Fp / eta ** 2
    upvp_U2 = -c_m ** 2 * np.abs(shear) * shear

    f = u_U
    fp = shear
    T = -eta * np.abs(fp) * fp

    E1 = np.zeros_like(F)
    E2 = np.zeros_like(F)
    E3 = np.zeros_like(F)
    for j in range(c_a_values.size):
        eta_j, F_j, f_j, fp_j = eta[:, j], F[:, j], f[:, j], fp[:, j]
        E1[:, j] = -c_a_values[j] * cumtrapz(eta_j, eta_j * f_j ** 2)
        E2[:, j] = (2.5 * cumtrapz(eta_j, eta_j * f_j ** 3)
                    - 1.5 * F_j * f_j ** 2)
        E3[:, j] = (-c_m ** 2 * eta_j * f_j * np.abs(fp_j) * fp_j
                    + c_m ** 2 * cumtrapz(eta_j, eta_j * np.abs(fp_j) * fp_j ** 2))

    return {"u_U": u_U, "v_U": v_U, "upvp_U2": upvp_U2, "f": f, "fp": fp,
            "T": T, "E1": E1, "E2": E2, "E3": E3}


def far_field_fit(sol, quantities, c_a=C_A, eta_threshold=0.22, f_threshold=1e-10):
    """Fit f ~ K exp(-alpha eta^2) in the far field and report the residual."""
    eta = sol["eta"]
    f = quantities["u_U"].copy()
    f[eta == 0] = 1.0

    F_inf = sol["F"][-1]
    alpha_far = c_a / (6.0 * F_inf)
    idx_far = (eta > eta_threshold) & (f > f_threshold)

    log_k_eta = np.log(f[idx_far]) + alpha_far * eta[idx_far] ** 2
    K = float(np.exp(np.mean(log_k_eta)))
    f_far = K * np.exp(-alpha_far * eta ** 2)
    relative_error = np.abs(f_far[idx_far] - f[idx_far]) / f[idx_far]

    print(f"K = {K:.4g}")
    print(f"Variation in log(K) = {np.std(log_k_eta, ddof=1):.3e}")  # MATLAB std: N-1
    print(f"Maximum relative error = {100 * relative_error.max():.2f} %")

    return {"f": f, "f_far": f_far, "idx_far": idx_far, "K": K,
            "alpha_far": alpha_far, "relative_error": relative_error}


def momentum_flux_ratio(eta_dj, u_U_dj, eta_uc_dns_shin=None, uc_dns_shin=None):
    """Cumulative M / (u_c Q) for the present solution and for Shin et al. (2017)."""
    result = {}
    with np.errstate(divide="ignore", invalid="ignore"):
        Q = cumtrapz(eta_dj, eta_dj * u_U_dj)
        M = cumtrapz(eta_dj, eta_dj * u_U_dj ** 2)
        result["Q"] = Q
        result["M"] = M
        result["C_A_bhaduri"] = M / Q
        # MATLAB built an n-by-n matrix here via ones(n); only element 1 is used.
        result["C_A_bhaduri_t"] = float(
            _trapz(eta_dj * u_U_dj ** 2, eta_dj) / _trapz(eta_dj * u_U_dj, eta_dj)
        )

        if eta_uc_dns_shin is not None:
            if eta_uc_dns_shin[0] > 0:
                eta_shin = np.concatenate(([0.0], eta_uc_dns_shin))
                f_shin = np.concatenate(([1.0], uc_dns_shin))
            else:  # MATLAB would error here; fall back to the raw data
                eta_shin, f_shin = eta_uc_dns_shin, uc_dns_shin
            Q_shin = cumtrapz(eta_shin, eta_shin * f_shin)
            M_shin = cumtrapz(eta_shin, eta_shin * f_shin ** 2)
            result["eta_shin"] = eta_shin
            result["f_shin"] = f_shin
            result["C_A_shin"] = M_shin / Q_shin
            result["C_A_shin_t"] = 2.1739 / 4.0

    return result


# =============================================================================
# Plotting
# =============================================================================

def _style(ax, xlabel, ylabel, xlim=None, ylim=None, fontsize=24):
    ax.set_xlabel(xlabel, fontsize=fontsize)
    ax.set_ylabel(ylabel, fontsize=fontsize)
    if xlim is not None:
        ax.set_xlim(xlim)
    if ylim is not None:
        ax.set_ylim(ylim)
    ax.tick_params(labelsize=fontsize)
    for spine in ax.spines.values():
        spine.set_visible(True)
    return ax


def _uncertainty_band(ax, eta_low, y_low, eta_high, y_high, color="b", alpha=0.3,
                      n=300, label=None):
    """The MATLAB ``fill([x fliplr(x)], [yh fliplr(yl)])`` uncertainty patches."""
    x = np.linspace(max(eta_low.min(), eta_high.min()),
                    min(eta_low.max(), eta_high.max()), n)
    ax.fill_between(x, interp1_linear(eta_low, y_low, x),
                    interp1_linear(eta_high, y_high, x),
                    color=color, alpha=alpha, edgecolor="none", label=label)


def case_colors(c_a_values):
    """MATLAB ``turbo(256)`` indexed by the normalised C_A of each case."""
    c_a_values = np.asarray(c_a_values, dtype=float)
    lo, hi = c_a_values.min(), c_a_values.max()
    if hi > lo:
        normalised = (c_a_values - lo) / (hi - lo)
    else:
        normalised = 0.5 * np.ones_like(c_a_values)
    table = plt.get_cmap("turbo")(np.linspace(0.0, 1.0, 256))
    return table[np.round(255 * normalised).astype(int)], lo, hi


def first_failed_case(f_sweep, tolerance=NEGATIVE_TOLERANCE):
    """Index of the first C_A case whose f dips negative; None if all are valid."""
    bad = np.any(f_sweep < -tolerance, axis=0)
    hits = np.flatnonzero(bad)
    return int(hits[0]) if hits.size else None


def plot_ca_sweep(eta_sweep, y_sweep, c_a_values, ylabel, ylim=None, first_bad=None,
                  title=None, stride=PLOT_STRIDE, xlim=(0, 0.3)):
    """One figure per sweep quantity: 301 lines coloured by C_A, plus a colorbar.

    The first case that violates f >= 0 is overdrawn in black and labelled.
    """
    colors, lo, hi = case_colors(c_a_values)
    bad = first_bad

    fig, ax = plt.subplots(figsize=(9, 7))
    for j in range(c_a_values.size):
        ax.plot(eta_sweep[::stride, j], y_sweep[::stride, j],
                color=colors[j], linewidth=2)
    if bad is not None:
        ax.plot(eta_sweep[::stride, bad], y_sweep[::stride, bad],
                color="k", linewidth=3,
                label=f"First failed case: $C_{{A}}={c_a_values[bad]:.3g}$")
        ax.legend(fontsize=18, loc="best")

    _style(ax, r"$\eta$", ylabel, xlim=xlim, ylim=ylim)
    if title:
        ax.set_title(title, fontsize=24)

    mappable = ScalarMappable(norm=Normalize(vmin=lo, vmax=hi), cmap="turbo")
    cbar = fig.colorbar(mappable, ax=ax, location="right")
    cbar.set_label(r"$C_{A}$", fontsize=24)
    cbar.ax.tick_params(labelsize=24)
    fig.tight_layout()
    return fig


def plot_axial_velocity(eta_fj, u_fj, eta_dj, u_dj, data):
    fig, ax = plt.subplots(figsize=(10, 7.5))
    if data:
        ax.scatter(data["eta_uc_dns_bremhorst"], data["uc_dns_bremhorst"], s=100,
                   marker="D", c=[C_BREMHORST], edgecolors=[C_BREMHORST],
                   label="Bremhorst and Hollis (1990)")
        ax.scatter(data["eta_uc_dns_boree"], data["uc_dns_boree"], s=100,
                   marker="D", c=[C_BOREE], edgecolors=[C_BOREE],
                   label="Boree et al. (1996)")
        ax.scatter(data["eta_uc_dns_cater"], data["uc_dns_cater"], s=100,
                   marker="D", c=[C_CATER], edgecolors=[C_CATER],
                   label="Cater et al. (2002)")
        ax.scatter(data["eta_uc_dns_shin"], data["uc_dns_shin"], s=100,
                   marker="s", c=[C_SHIN], edgecolors=[C_SHIN],
                   label="Shin et al. (2017)")
    ax.plot(eta_fj, u_fj, color="r", linewidth=2, linestyle="--",
            label="Present solution: steady jet")
    ax.plot(eta_dj, u_dj, color="k", linewidth=2,
            label="Present solution: decelerating jet")
    if data:
        _uncertainty_band(ax, data["eta_uc_dns_shin_low"], data["uc_dns_shin_low"],
                          data["eta_uc_dns_shin_high"], data["uc_dns_shin_high"])
    _style(ax, r"$\eta$", r"$\overline{u}/\overline{u}_{c}$", (0, 0.3), (0, 1.2))
    ax.legend(fontsize=14)
    fig.tight_layout()
    return fig


def plot_asymptote_match(eta_dj, u_dj, far):
    idx = far["idx_far"]
    fig, ax = plt.subplots(figsize=(9, 7))
    ax.plot(eta_dj, u_dj, color="k", linewidth=2,
            label="Present solution: decelerating jet")
    ax.plot(eta_dj[idx], far["f_far"][idx], color=(0.85, 0.1, 0.1), linewidth=2.5,
            linestyle="--", marker="o", markersize=5, markevery=1000,
            markerfacecolor=(0.85, 0.1, 0.1), markeredgecolor=(0.85, 0.1, 0.1),
            label="Far-field asymptote")
    _style(ax, r"$\eta$", r"$\overline{u}/\overline{u}_{c}$", (0.2, 0.3), (0, 0.0015))
    ax.legend(fontsize=16)
    fig.tight_layout()
    return fig


def plot_radial_velocity(eta_fj, v_fj, eta_dj, v_dj, data):
    fig, ax = plt.subplots(figsize=(9.5, 7.5))
    if data:
        ax.scatter(data["eta_ur_dns_shin"], data["ur_dns_shin"], s=100, marker="s",
                   c=[C_SHIN], edgecolors=[C_SHIN], label="Shin et al. (2017)")
    ax.plot(eta_fj, v_fj, color="r", linewidth=2, linestyle="--",
            label="Present solution: steady jet")
    ax.plot(eta_dj, v_dj, color="k", linewidth=2,
            label="Present solution: decelerating jet")
    if data:
        _uncertainty_band(ax, data["eta_ur_dns_shin_low"], data["ur_dns_shin_low"],
                          data["eta_ur_dns_shin_high"], data["ur_dns_shin_high"])
    ax.axhline(0.0, linestyle="-.", color="k", linewidth=1.5)
    _style(ax, r"$\eta$", r"$\overline{v}/\overline{u}_{c}$", (0, 0.3), (-0.09, 0.04))
    ax.legend(fontsize=16)
    fig.tight_layout()
    return fig


def plot_reynolds_stress(eta_fj, uv_fj, eta_dj, uv_dj, data):
    fig, ax = plt.subplots(figsize=(10, 7.5))
    if data:
        ax.scatter(data["eta_upxupr_dns_bremhorst"], data["upxupr_dns_bremhorst"],
                   s=100, marker="D", c=[C_BREMHORST], edgecolors=[C_BREMHORST],
                   label="Bremhorst and Hollis (1990)")
        ax.scatter(data["eta_upxupr_dns_cater"], data["upxupr_dns_cater"], s=100,
                   marker="D", c=[C_CATER], edgecolors=[C_CATER],
                   label="Cater et al. (2002)")
        ax.scatter(data["eta_upxupr_dns_shin"], data["upxupr_dns_shin"], s=100,
                   marker="s", c=[C_SHIN], edgecolors=[C_SHIN],
                   label="Shin et al. (2017)")
    ax.plot(eta_fj, uv_fj, color="r", linewidth=2, linestyle="--",
            label="Present solution: steady jet")
    ax.plot(eta_dj, uv_dj, color="k", linewidth=2,
            label="Present solution: decelerating jet")
    if data:
        _uncertainty_band(ax, data["eta_upxupr_dns_shin_low"],
                          data["upxupr_dns_shin_low"],
                          data["eta_upxupr_dns_shin_high"],
                          data["upxupr_dns_shin_high"])
    _style(ax, r"$\eta$", r"$\overline{u'v'}/\overline{u}_{c}^{2}$",
           (0, 0.3), (0, 0.08))
    ax.legend(fontsize=14)
    fig.tight_layout()
    return fig


def plot_momentum_flux_ratio(eta_dj, mq):
    fig, ax = plt.subplots(figsize=(10, 7.5))
    if "eta_shin" in mq:
        ax.scatter(mq["eta_shin"], mq["C_A_shin"], s=100, marker="s", c=[C_SHIN],
                   edgecolors=[C_SHIN],
                   label=r"Cumulative $M/(\overline{u}_{c}Q)$ from Shin et al. (2017)")
        ax.plot([0, 0.3], [mq["C_A_shin_t"]] * 2, "--", color=C_SHIN, linewidth=2,
                label=r"Reported $C_{A}/4$ by Shin et al. (2017)")
    ax.plot(eta_dj, mq["C_A_bhaduri"], "k-", linewidth=2,
            label=r"Cumulative $M/(\overline{u}_{c}Q)$ in present solution")
    ax.plot([0, 0.3], [mq["C_A_bhaduri_t"]] * 2, "k--", linewidth=2,
            label=r"Asymptotic $C_{A}/4$ in present solution")
    _style(ax, r"$\eta$", r"$M/(\overline{u}_{c}Q)$", (0, 0.3), (0, 1.3))
    ax.legend(fontsize=13)
    fig.tight_layout()
    return fig


def contour_fields(eta_dj, u_dj, v_dj, uv_dj, c_a=C_A,
                   z_min=R_MIN, z_max=2.0, nz=400, nr=300, r_max=0.3):
    """Project the self-similar profiles back onto the (z, r) plane."""
    zv = np.linspace(z_min, z_max, nz)
    rv = np.linspace(0.0, r_max, nr)
    Z, R = np.meshgrid(zv, rv)
    ETA = R / Z

    u_eta = interp1_pchip(eta_dj, u_dj, ETA, 0.0)
    v_eta = interp1_pchip(eta_dj, v_dj, ETA, 0.0)
    uv_eta = interp1_pchip(eta_dj, uv_dj, ETA, 0.0)

    Uc = Z / (c_a * (69 - 14))
    U_half = Uc * u_eta
    V_half = Uc * v_eta
    UV_half = Uc ** 2 * uv_eta

    # Mirror about the axis (skip the r = 0 row so it is not duplicated)
    def mirror(top, negate=False):
        bottom = np.flipud(top[1:, :])
        return np.vstack([-bottom if negate else bottom, top])

    R_full = mirror(R, negate=True)
    Z_full = mirror(Z)
    U_full = mirror(U_half)
    V_full = mirror(V_half)
    UV_full = mirror(UV_half)

    def normalise(field, use_abs):
        peak = np.max(np.abs(field) if use_abs else field, axis=0)
        peak = np.where(peak == 0, 1.0, peak)
        out = field / peak
        return np.where(np.isfinite(out), out, 0.0)

    return {
        "Z": Z_full, "R": R_full,
        "U": normalise(U_full, use_abs=False),
        "V": normalise(V_full, use_abs=True),
        "UV": normalise(UV_full, use_abs=True),
    }


def plot_contour(Z, R, field, title, levels, clim, cmap):
    fig, ax = plt.subplots(figsize=(10, 8))
    contour = ax.contourf(Z, R, field, levels=levels, cmap=cmap)
    contour.set_clim(*clim)
    cbar = fig.colorbar(contour, ax=ax)
    cbar.ax.tick_params(labelsize=20)
    _style(ax, r"$z-z_{0}$", r"$r$", (0, 1), (-0.3, 0.3))
    ax.set_title(title, fontsize=24)
    ax.set_box_aspect(1 / 1.2)          # MATLAB pbaspect([1.2 1 1])
    fig.tight_layout()
    return fig


# =============================================================================
# Driver
# =============================================================================

def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__,
                                     formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data-dir", default=".",
                        help="folder containing Validation_data.xlsx and C_A.xlsx")
    parser.add_argument("--deta", type=float, default=DETA,
                        help="Euler step in eta (default 1e-5)")
    parser.add_argument("--skip-validation", action="store_true",
                        help="run the solver without reading the Excel data")
    parser.add_argument("--skip-sweep", action="store_true",
                        help="skip the 301-case C_A sweep and its figures")
    parser.add_argument("--save-dir", default=None, help="write figures here as PNG")
    parser.add_argument("--no-show", action="store_true", help="do not open figure windows")
    args = parser.parse_args(argv)

    deta = args.deta

    # --- Validation data -----------------------------------------------------
    data = None
    if not args.skip_validation:
        data = load_validation_data(ExcelReader(args.data_dir))

    # --- Steady jet ----------------------------------------------------------
    fj = integrate_steady_jet(deta=deta)
    fj_q = steady_jet_quantities(fj)

    # --- Decelerating jet ----------------------------------------------------
    dj = integrate_decelerating_jet(deta=deta)
    dj_q = decelerating_jet_quantities(dj)

    # --- Far-field condition -------------------------------------------------
    far = far_field_fit(dj, dj_q)

    # --- M/Q estimation ------------------------------------------------------
    mq = momentum_flux_ratio(
        dj["eta"], dj_q["u_U"],
        data["eta_uc_dns_shin"] if data else None,
        data["uc_dns_shin"] if data else None,
    )

    figures = {}

    # --- Validation figures --------------------------------------------------
    figures["axial_velocity"] = plot_axial_velocity(
        fj["eta"], fj_q["u_U"], dj["eta"], dj_q["u_U"], data)
    figures["axial_velocity_asymptote"] = plot_asymptote_match(
        dj["eta"], dj_q["u_U"], far)
    figures["radial_velocity"] = plot_radial_velocity(
        fj["eta"], fj_q["v_U"], dj["eta"], dj_q["v_U"], data)
    figures["reynolds_stress"] = plot_reynolds_stress(
        fj["eta"], fj_q["upvp_U2"], dj["eta"], dj_q["upvp_U2"], data)
    figures["momentum_flux_ratio"] = plot_momentum_flux_ratio(dj["eta"], mq)

    # --- C_A sweep -----------------------------------------------------------
    if not args.skip_sweep:
        # MATLAB [C_Amin:0.01:C_Amax]; linspace hits the endpoint exactly, as
        # the colon operator does, whereas np.arange drifts past it.
        n_cases = int(round((C_A_MAX - C_A_MIN) / C_A_STEP)) + 1
        c_a_values = np.linspace(C_A_MIN, C_A_MAX, n_cases)
        sweep = integrate_decelerating_sweep(c_a_values, deta=deta)
        sq = sweep_quantities(sweep)

        bad = first_failed_case(sq["f"])
        if bad is None:
            print("All C_A cases satisfy f >= 0.")
        else:
            print(f"First failed case: C_A = {c_a_values[bad]:.3g} (case {bad + 1})")

        eta_s = sweep["eta"]
        panels = [
            ("sweep_axial_velocity", sq["u_U"], r"$\overline{u}/\overline{u}_{c}$", (-0.4, 1.1)),
            ("sweep_radial_velocity", sq["v_U"], r"$\overline{v}/\overline{u}_{c}$", (-0.16, 0.02)),
            ("sweep_reynolds_stress", sq["upvp_U2"], r"$\overline{u'v'}/\overline{u}_{c}^{2}$", (-0.03, 0.06)),
            ("sweep_f_criterion", sq["f"], r"$f$", (-0.4, 1.1)),
            ("sweep_D_criterion", sq["T"], r"$-\eta |f^{\prime}|f^{\prime}$", None),
            ("sweep_entrainment", sweep["F"], r"$Q/2\pi\overline{u}_{c}\delta^{2}$", None),
            ("energy_temporal", sq["E1"], r"$-C_A\int_{0}^{\eta}\eta f^2\,d\eta$", (-0.06, 0)),
            ("energy_advection", sq["E2"],
             r"$\frac{5}{2}\int_{0}^{\eta}\eta f^3\,d\eta-\frac{3}{2}Ff^2$", (0, 0.05)),
            ("energy_diffusion", sq["E3"],
             r"$C_m^2\int_{0}^{\eta}\eta|f^{\prime\prime}|(f^{\prime\prime})^2\,d\eta"
             r"-C_m^2\eta f|f^{\prime\prime}|f^{\prime\prime}$", (0, 0.005)),
        ]
        for name, field, label, ylim in panels:
            figures[name] = plot_ca_sweep(eta_s, field, c_a_values, label,
                                          ylim=ylim, first_bad=bad)

    # --- Contours ------------------------------------------------------------
    fields = contour_fields(dj["eta"], dj_q["u_U"], dj_q["v_U"], dj_q["upvp_U2"])
    cmap = viridis_white()
    figures["contour_axial_velocity"] = plot_contour(
        fields["Z"], fields["R"], fields["U"],
        r"$\overline{u}/\overline{u}_{c}$", 10, (0, 1), cmap)
    figures["contour_radial_velocity"] = plot_contour(
        fields["Z"], fields["R"], fields["V"],
        r"$\overline{v}/\overline{u}_{c}$", np.linspace(-1, 1, 31), (-1, 1), cmap)
    figures["contour_reynolds_stress"] = plot_contour(
        fields["Z"], fields["R"], fields["UV"],
        r"$\overline{u'v'}/\overline{u}_{c}^{2}$", np.linspace(-1, 1, 31), (-1, 1), cmap)

    # --- Output --------------------------------------------------------------
    if args.save_dir:
        out = Path(args.save_dir)
        out.mkdir(parents=True, exist_ok=True)
        for name, fig in figures.items():
            fig.savefig(out / f"{name}.png", dpi=200, bbox_inches="tight")
        print(f"Saved {len(figures)} figures to {out.resolve()}")

    if not args.no_show:
        plt.show()

    return figures


if __name__ == "__main__":
    main()
