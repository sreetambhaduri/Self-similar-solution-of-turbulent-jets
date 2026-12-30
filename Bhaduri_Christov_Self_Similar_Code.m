%% Self similar solution of jets
%% Developed by Sreetam Bhaduri and Ivan C. Christov
clear all;
clc;
%% Global plotting styles
set(groot,'defaultTextInterpreter','latex');
set(groot,'defaultAxesTickLabelInterpreter','latex');
set(groot,'defaultLegendInterpreter','latex');
set(groot,'defaultTextFontName','Times New Roman');
set(groot,'defaultAxesFontName','Times New Roman')
%% Definition
%% Steady jet
global eta_min_fj eta_max_fj z0_fj deta C_m;
r_min = 1e-5;
eta_max_fj = 0.3; % Panchapakesan & Lumley (1993)
z_fj = 16; % Chosen such that the (z-z0) = 1
z0_fj = 15; % Panchapakesan & Lumley (1993)
r_max_fj = eta_max_fj*(z_fj-z0_fj);
eta_min_fj = r_min/(z_fj-z0_fj);
deta = 1e-5; % eta_min_fj;
eta_fj = linspace(eta_min_fj,eta_max_fj,deta);
C_m = 0.022; % Calibrated on the half-width of the steady jet, Panchapakesan & Lumley (1993)
B = 6.2; % Hussein et al. (1994)
Re_j = 11000; % Panchapakesan & Lumley (1993)
Re_c = B*Re_j; % Hussein et al. (1994)
%% Decelerating jet
global eta_min_dj eta_max_dj z0_dj C_A;
eta_max_dj = 0.3; % Shin et al.(2017)
z_dj = 3.3; % Chosen such that the (z-z0) = 1
z0_dj = 2.3; % Shin et al.(2017)
r_max_dj = eta_max_dj*(z_dj-z0_dj);
eta_min_dj = r_min/(z_dj-z0_dj);
eta_dj = linspace(eta_min_dj,eta_max_dj,deta);
%% Validation data
%% DNS data Shin
eta_uc_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',9,'A2:A21');
uc_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',9,'B2:B21');
eta_ur_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',7,'A2:A34');
ur_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',7,'B2:B34');
eta_upxupr_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',3,'A2:A26');
upxupr_dns_shin = xlsread('Validation_data_BCPGZ.xlsx',3,'B2:B26');
% Full DNS profile for Fig. 3(d): download Data_figure_3a.txt from https://doi.org/10.7488/ds/2107
% (Shin et al. 2017, CC BY-NC-ND: do not add this file to GitHub)
data_3a_shin = load('Data_figure_3a.txt');
%% Experimental data Cater
eta_uc_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',15,'A2:A21');
uc_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',15,'B2:B21');
eta_upxupx_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',16,'A2:A21');
upxupx_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',16,'B2:B21');
eta_upxupr_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',17,'A2:A21');
upxupr_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',17,'B2:B21');
%% C_A data Shin
t_tau1 = xlsread('C_A.xlsx',1,'A2:A21');
invC_A1 = xlsread('C_A.xlsx',1,'B2:B21');
t_tau2 = xlsread('C_A.xlsx',2,'A2:A21');
invC_A2 = xlsread('C_A.xlsx',2,'B2:B21');
t_tau3 = xlsread('C_A.xlsx',3,'A2:A21');
invC_A3 = xlsread('C_A.xlsx',3,'B2:B21');
t_tau4 = xlsread('C_A.xlsx',4,'A2:A21');
invC_A4 = xlsread('C_A.xlsx',4,'B2:B21');
t_tau5 = xlsread('C_A.xlsx',5,'A2:A21');
invC_A5 = xlsread('C_A.xlsx',5,'B2:B21');
t_tau6 = xlsread('C_A.xlsx',6,'A2:A21');
invC_A6 = xlsread('C_A.xlsx',6,'B2:B21');
t_tau7 = xlsread('C_A.xlsx',7,'A2:A21');
invC_A7 = xlsread('C_A.xlsx',7,'B2:B21');
t_tau8 = xlsread('C_A.xlsx',8,'A2:A21');
invC_A8 = xlsread('C_A.xlsx',8,'B2:B21');
t_tau9 = xlsread('C_A.xlsx',9,'A2:A21');
invC_A9 = xlsread('C_A.xlsx',9,'B2:B21');
%% Shin uncertainty
eta_uc_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',9,'F2:F33');
uc_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',9,'G2:G33');
eta_uc_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',9,'L2:L33');
uc_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',9,'M2:M33');
eta_ur_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',7,'P2:P34');
ur_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',7,'Q2:Q34');
eta_ur_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',7,'L2:L33');
ur_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',7,'M2:M33');
eta_upxupr_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',3,'H2:H34');
upxupr_dns_shin_high = xlsread('Validation_data_BCPGZ.xlsx',3,'I2:I34');
eta_upxupr_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',3,'N2:N34');
upxupr_dns_shin_low = xlsread('Validation_data_BCPGZ.xlsx',3,'O2:O34');
%% Experimental data Boree
eta_uc_dns_boree = xlsread('Validation_data_BCPGZ.xlsx',14,'A2:A23');
uc_dns_boree = xlsread('Validation_data_BCPGZ.xlsx',14,'B2:B23');
%% Experimental data Lumley
eta_uc_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',11,'A2:A27');
uc_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',11,'B2:B27');
eta_ur_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',12,'A2:A27');
ur_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',12,'B2:B27');
eta_upxupr_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',13,'A2:A38');
upxupr_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',13,'B2:B38');
%% Time constant
for i = 1:length(invC_A1)
    t_tauv(i) = (t_tau1(i)+t_tau2(i)+t_tau3(i)+t_tau4(i)+t_tau5(i)+t_tau6(i)+t_tau7(i)+t_tau8(i)+t_tau9(i))/9;
    invC_Av(i) = (invC_A1(i)+invC_A2(i)+invC_A3(i)+invC_A4(i)+invC_A5(i)+invC_A6(i)+invC_A7(i)+invC_A8(i)+invC_A9(i))/9;
end
C_Amax = 4;
C_Amin = 1;
C_A = 2.0273; % Satisfying the admissibility limit if C_A, Shin et al.(2017) C_A = 2.17
C_A_minmax = unique(round([C_Amin:0.01:C_Amax,2.025:0.0001:2.028],4));
%% Boundary conditions
%% Steady jet
F0_fj = 0.5*eta_min_fj^2;
Fp0_fj = eta_min_fj;
Fpp0_fj = 1;
Fppp0_fj = 0;
%% Decelerating jet
F0_dj = 0.5*eta_min_dj^2;
Fp0_dj = eta_min_dj;
Fpp0_dj = 1;
Fppp0_dj = 0;
%% Initial conditions
%% Steady jet
eta_fj(1) = eta_min_fj;
F_fj(1) = F0_fj;
Fp_fj(1) = Fp0_fj;
Fpp_fj(1) = Fpp0_fj;
Fppp_fj(1) = Fppp0_fj;
%% Decelerating jet
eta_dj(1) = eta_min_dj;
F_dj(1) = F0_dj;
Fp_dj(1) = Fp0_dj;
Fpp_dj(1) = Fpp0_dj;
Fppp_dj(1) = Fppp0_dj;
%% Decelerating jet varying C_A
eta_dj_minmax(1,1:length(C_A_minmax)) = eta_min_dj;
F_dj_minmax(1,1:length(C_A_minmax)) = F0_dj;
Fp_dj_minmax(1,1:length(C_A_minmax)) = Fp0_dj;
Fpp_dj_minmax(1,1:length(C_A_minmax)) = Fpp0_dj;
Fppp_dj_minmax(1,1:length(C_A_minmax)) = Fppp0_dj;
%% Calculation loop
etaGrid = eta_min_dj:deta:eta_max_dj;
if etaGrid(end) < eta_max_dj
    etaGrid(end+1) = eta_max_dj;
end
odeOpts = odeset('RelTol',1e-6,'AbsTol',1e-9);
%% Steady jet
[eta_fj,y_fj] = ode15s(@(eta,y) steadyJetRHS(eta,y,C_m,Re_c), ...
    etaGrid, [F0_fj; Fp0_fj; Fpp0_fj], odeOpts);

F_fj = y_fj(:,1);
Fp_fj = y_fj(:,2);
Fpp_fj = y_fj(:,3);

%% Decelerating jet
[eta_dj,y_dj] = ode15s(@(eta,y) deceleratingJetRHS(eta,y,C_A,C_m,r_min), ...
    etaGrid, [F0_dj; Fp0_dj; Fpp0_dj], odeOpts);

F_dj = y_dj(:,1);
Fp_dj = y_dj(:,2);
Fpp_dj = y_dj(:,3);

%% Decelerating jet varying C_A
nCases = numel(C_A_minmax);
nEta = numel(etaGrid);

eta_dj_minmax = zeros(nEta,nCases);
F_dj_minmax = zeros(nEta,nCases);
Fp_dj_minmax = zeros(nEta,nCases);
Fpp_dj_minmax = zeros(nEta,nCases);

hWait = waitbar(0,'Starting calculations...','Name','Decelerating jet progress');
set(findall(hWait,'Type','text'),'Interpreter','none');

for j = 1:nCases
    [etaSol,ySol] = ode15s(@(eta,y) deceleratingJetRHS(eta,y,C_A_minmax(j),C_m,r_min), ...
        etaGrid, [F0_dj; Fp0_dj; Fpp0_dj], odeOpts);

    eta_dj_minmax(:,j) = etaSol;
    F_dj_minmax(:,j) = ySol(:,1);
    Fp_dj_minmax(:,j) = ySol(:,2);
    Fpp_dj_minmax(:,j) = ySol(:,3);

    waitbar(j/nCases,hWait,sprintf('Completed case %d of %d',j,nCases));
end

waitbar(1,hWait,'Calculation complete');
pause(0.2);
close(hWait);

%% Flow parameter calculations
%% Steady jet
u_U_fj = Fp_fj./eta_fj;
v_U_fj = (Fp_fj - F_fj./eta_fj);
upvp_U2_fj = -C_m^2.*abs(Fpp_fj./eta_fj - Fp_fj./eta_fj.^2).*(Fpp_fj./eta_fj - Fp_fj./eta_fj.^2);
%% Decelerating jet
u_U_dj = Fp_dj./eta_dj;
v_U_dj = (Fp_dj - 3.*F_dj./eta_dj);
upvp_U2_dj = -C_m^2.*abs(Fpp_dj./eta_dj - Fp_dj./eta_dj.^2).*(Fpp_dj./eta_dj - Fp_dj./eta_dj.^2);
%% Decelerating jet varying C_A
u_U_dj_minmax = zeros(size(Fp_dj_minmax));
v_U_dj_minmax = zeros(size(Fp_dj_minmax));
upvp_U2_dj_minmax = zeros(size(Fp_dj_minmax));
f_dj_minmax = zeros(size(Fp_dj_minmax));
fp_dj_minmax = zeros(size(Fp_dj_minmax));
T = zeros(size(Fp_dj_minmax));
E1 = zeros(size(Fp_dj_minmax));
E2 = zeros(size(Fp_dj_minmax));
E3 = zeros(size(Fp_dj_minmax));
for j = 1:length(C_A_minmax)
    u_U_dj_minmax(:,j) = Fp_dj_minmax(:,j)./eta_dj_minmax(:,j);
    v_U_dj_minmax(:,j) = (Fp_dj_minmax(:,j) - 3.*F_dj_minmax(:,j)./eta_dj_minmax(:,j));
    upvp_U2_dj_minmax(:,j) = -C_m^2.*abs(Fpp_dj_minmax(:,j)./eta_dj_minmax(:,j)...
                             - Fp_dj_minmax(:,j)./eta_dj_minmax(:,j).^2).*(Fpp_dj_minmax(:,j)./eta_dj_minmax(:,j)...
                             - Fp_dj_minmax(:,j)./eta_dj_minmax(:,j).^2);
    f_dj_minmax(:,j) = u_U_dj_minmax(:,j);
    fp_dj_minmax(:,j) = (Fpp_dj_minmax(:,j)./eta_dj_minmax(:,j)) - (Fp_dj_minmax(:,j)./eta_dj_minmax(:,j).^2);
    T(:,j) = -eta_dj_minmax(:,j).*abs(fp_dj_minmax(:,j)).*(fp_dj_minmax(:,j));
    E1(:,j) = -C_A_minmax(:,j).*cumtrapz(eta_dj_minmax(:,j),eta_dj_minmax(:,j).*(f_dj_minmax(:,j)).^2);
    E2(:,j) = (5/2).*cumtrapz(eta_dj_minmax(:,j),eta_dj_minmax(:,j).*(f_dj_minmax(:,j)).^3) - (3/2).*F_dj_minmax(:,j).*(f_dj_minmax(:,j)).^2;
    E3(:,j) = - C_m^2.*eta_dj_minmax(:,j).*f_dj_minmax(:,j).*abs(fp_dj_minmax(:,j)).*fp_dj_minmax(:,j)...
              + C_m^2.*cumtrapz(eta_dj_minmax(:,j),eta_dj_minmax(:,j).*abs(fp_dj_minmax(:,j)).*(fp_dj_minmax(:,j)).^2);
end
%% Far field condition
f_dj = Fp_dj./eta_dj;
f_dj(eta_dj==0) = 1;
F_inf = F_dj(end);
alpha_far = C_A/(6*F_inf);
idx_far = eta_dj > 0.22 & f_dj > 1e-10;
logK_eta = log(f_dj(idx_far)) + alpha_far.*eta_dj(idx_far).^2;
K = exp(mean(logK_eta));
assert(isscalar(K));
f_far_dj = K.*exp(-alpha_far.*eta_dj.^2);
relative_error = abs(f_far_dj(idx_far)-f_dj(idx_far))./f_dj(idx_far);
fprintf('K = %.4g\n',K);
fprintf('Variation in log(K) = %.3f\n',std(logK_eta));
fprintf('Maximum relative error = %.2f %%\n',100*max(relative_error));
%% M/Q estimation
%% Validation data
eta_shin = data_3a_shin(1069:2068,1); % decelerating jet
f_shin = data_3a_shin(1069:2068,2);
Q_shin = cumtrapz(eta_shin,eta_shin.*f_shin);
M_shin = cumtrapz(eta_shin,eta_shin.*f_shin.^2);
C_A_shin = M_shin./Q_shin;
C_A_shin_t = (2.1739/4).*ones(length(eta_shin));
%% Present solution
Q = cumtrapz(eta_dj,eta_dj.*u_U_dj);
M = cumtrapz(eta_dj,eta_dj.*u_U_dj.^2);
C_A_bhaduri = M./Q;
C_A_bhaduri_t = trapz(eta_dj,eta_dj.*u_U_dj.^2)/trapz(eta_dj,eta_dj.*u_U_dj).*ones(length(eta_shin));
%% Edge location
edge_deta = find(Fp_dj./eta_dj < r_min,1,'first');
fprintf('Theoretical edge location for decelerating jet = %.3f\n',2.79*C_m^(2/3));
fprintf('Solved edge location for decelerating jet = %.3f\n',eta_dj(edge_deta));
%% Eigenvalues for decelerating jet to find CA
r = f_dj_minmax(end,:);
j = find(r(1:end-1).*r(2:end)<0);
CA_eigenvalues = C_A_minmax(j) - r(j).*(C_A_minmax(j+1) - C_A_minmax(j))./(r(j+1) - r(j));
fprintf('C_A = %.3f\n',CA_eigenvalues);
%% Far-field boundary values
F_fj_inf = interp1(eta_fj,F_fj,eta_max_fj,'linear');
F_dj_inf = interp1(eta_dj,F_dj,eta_max_dj,'linear');
fprintf('Steady jet: F(0.3) = %.4f\n',F_fj_inf);
fprintf('Decelerating jet: F(0.3) = %.4f\n',F_dj_inf);
%% Plot generation
%% Color definition
cLumley     = [240 228 66]/255;         % Golden yellow
cBoree      = [204 121 167]/255;        % Reddish purple
cCater      = [86 180 233]/255;         % Sky blue
cShin       = [213 94 0]/255;           % Vermilion
cSolution   = 'k';                      % Black
%% Axial velocity
figure('Units','inches','Position',[1 1 5.6 4.7]); % size in the paper
axes('Position',[0.10 0.69 0.37 0.265]);
h1 = scatter(eta_uc_dns_lumley,uc_dns_lumley,12,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
h3 = scatter(eta_uc_dns_cater,uc_dns_cater,12,'Marker','diamond','MarkerFaceColor',cCater,'MarkerEdgeColor',cCater);
hold on;
h4 = scatter(eta_uc_dns_shin,uc_dns_shin,12,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
h2 = scatter(eta_uc_dns_boree,uc_dns_boree,12,'Marker','diamond','MarkerFaceColor',cBoree,'MarkerEdgeColor',cBoree);
hold on;
h6 = plot(eta_fj,u_U_fj,'Color','r','LineWidth',1.25,'LineStyle','--');
hold on;
h7 = plot(eta_dj,u_U_dj,'Color','k','LineWidth',1.25);
x_common_uc = linspace(max(min(eta_uc_dns_shin_low),min(eta_uc_dns_shin_high)),...
        min(max(eta_uc_dns_shin_low),max(eta_uc_dns_shin_high)),300);
y_high_uc = interp1(eta_uc_dns_shin_high,uc_dns_shin_high,x_common_uc,'linear');
y_low_uc  = interp1(eta_uc_dns_shin_low,uc_dns_shin_low,x_common_uc,'linear');
h5 = fill([x_common_uc fliplr(x_common_uc)],[y_high_uc fliplr(y_low_uc)],[0.7 0.7 1],'EdgeColor','none');
uistack(h5,'bottom');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
xlim([0 0.3]);
ylim([0 1.2]);
box on;
set(gca,'FontSize',9,'FontName','Times New Roman');
text(-0.24,1.08,'(a)','Units','normalized','FontSize',10);
h = legend([h4 h2 h1 h3 h5 h7 h6],{'Shin et al. (2017), DNS, decelerating','Bor\''{e}e et al. (1996), expt., decelerating',...
    'Panchapakesan and Lumley (1993), expt., steady','Cater and Soria (2002), expt., synthetic',...
    'Shin et al. (2017), $\pm1$ std. dev.','present solution: decelerating jet','present solution: steady jet'},...
    'Interpreter','latex','FontSize',9,'Box','off','NumColumns',2);
set(h,'Position',[0.08 0.01 0.88 0.17]);
%% Radial velocity
axes('Position',[0.61 0.69 0.37 0.265]);
scatter(eta_ur_dns_lumley,ur_dns_lumley,12,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
scatter(eta_ur_dns_shin,ur_dns_shin,12,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
plot(eta_fj,v_U_fj,'Color','r','LineWidth',1.25,'LineStyle','--');
hold on;
plot(eta_dj,v_U_dj,'Color','k','LineWidth',1.25);
x_common_ur = linspace(max(min(eta_ur_dns_shin_low),min(eta_ur_dns_shin_high)),min(max(eta_ur_dns_shin_low),max(eta_ur_dns_shin_high)),300);
y_high_ur = interp1(eta_ur_dns_shin_high,ur_dns_shin_high,x_common_ur,'linear');
y_low_ur  = interp1(eta_ur_dns_shin_low,ur_dns_shin_low,x_common_ur,'linear');
h5 = fill([x_common_ur fliplr(x_common_ur)],[y_high_ur fliplr(y_low_ur)],[0.7 0.7 1],'EdgeColor','none');
uistack(h5,'bottom');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
xlim([0 0.3]);
ylim([-0.1 0.03]);
box on;
set(gca,'FontSize',9,'FontName','Times New Roman');
yline(0,'LineStyle','-','Color','k','LineWidth',0.5,'HandleVisibility','off');
text(-0.24,1.08,'(b)','Units','normalized','FontSize',10);
%% Reynolds stress
axes('Position',[0.10 0.29 0.37 0.265]);
scatter(eta_upxupr_dns_lumley,upxupr_dns_lumley,12,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
scatter(eta_upxupr_dns_cater,upxupr_dns_cater,12,'Marker','diamond','MarkerFaceColor',cCater,'MarkerEdgeColor',cCater);
hold on;
scatter(eta_upxupr_dns_shin,upxupr_dns_shin,12,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
plot(eta_fj,upvp_U2_fj,'Color','r','LineWidth',1.25,'LineStyle','--');
hold on;
plot(eta_dj,upvp_U2_dj,'Color','k','LineWidth',1.25);
x_common_upxupr = linspace(max(min(eta_upxupr_dns_shin_low),min(eta_upxupr_dns_shin_high)),min(max(eta_upxupr_dns_shin_low),max(eta_upxupr_dns_shin_high)),300);
y_high_upxupr = interp1(eta_upxupr_dns_shin_high,upxupr_dns_shin_high,x_common_upxupr,'linear');
y_low_upxupr  = interp1(eta_upxupr_dns_shin_low,upxupr_dns_shin_low,x_common_upxupr,'linear');
h5 = fill([x_common_upxupr fliplr(x_common_upxupr)],[y_high_upxupr fliplr(y_low_upxupr)],[0.7 0.7 1],'EdgeColor','none');
uistack(h5,'bottom');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
xlim([0 0.3]);
ylim([0 0.04]);
box on;
set(gca,'FontSize',9,'FontName','Times New Roman');
text(-0.24,1.08,'(c)','Units','normalized','FontSize',10);
%% C_A
axes('Position',[0.61 0.29 0.37 0.265]);
hold on;
scatter(eta_shin(21:40:end),C_A_shin(21:40:end),12,'square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
plot([0 0.5],C_A_shin_t(1)*[1 1],'-.','Color',cShin,'LineWidth',1);
plot([eta_dj(:); 0.5],[C_A_bhaduri(:); C_A_bhaduri(end)],'k-','LineWidth',1.25); % constant beyond the edge of the jet
plot([0 0.5],C_A_bhaduri_t(1)*[1 1],'k:','LineWidth',1);
xlabel('$\eta$','Interpreter','latex');
ylabel('$M/(\overline{u}_{c}Q)$','Interpreter','latex');
xlim([0 0.5]);
ylim([0.4 1.02]);
box on;
set(gca,'FontSize',9,'FontName','Times New Roman');
text(0.02,0.455,'$C_{A}^{*}/4=0.507$','FontSize',8);
text(0.27,0.60,'reported fit, $0.5435$','FontSize',8,'Color',cShin);
text(-0.24,1.08,'(d)','Units','normalized','FontSize',10);
exportgraphics(gcf,'validation_dec.eps','ContentType','vector');
%% Axial velocity asymptote match
figure('Units','inches','Position',[1 1 5.6 2.6]);
plot(eta_dj,u_U_dj,'Color','k','LineWidth',2);
hold on;
plot(eta_dj(idx_far),f_far_dj(idx_far),'Color',[0.85 0.1 0.1],'LineWidth',2.5,'LineStyle','--','Marker','o','MarkerSize',5, ...
    'MarkerFaceColor',[0.85 0.1 0.1],'MarkerEdgeColor',[0.85 0.1 0.1],'MarkerIndices',1:1e3:nnz(idx_far));
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
xlim([0.2 0.3]);
ylim([0 0.00005]);
box on;
pbaspect([1 1 1]);
set(gca,'FontSize',9,'FontName','Times New Roman');
legend({'Present solution: decelerating jet','Far-field asymptote'},...
    'FontSize',9,'FontName','Times New Roman','Location','northeastoutside');
%% Decelerating jet varying C_A
%% Set cutoff value
negativeTolerance = 1e-8;
nCases = numel(C_A_minmax);
firstBadCase = find(any(f_dj_minmax<-negativeTolerance,1),1,'first');
if isempty(firstBadCase)
    validCases = 1:nCases;
    C_A_cutoff = NaN;
else
    validCases = 1:firstBadCase-1;
    C_A_cutoff = C_A_minmax(firstBadCase);
end
%% Axial velocity
figure('Units','inches','Position',[1 1 7 2.1]); % size in the paper
ax = axes('Position',[0.075 0.20 0.21 0.70]);
hold(ax,'on');
nCases = numel(C_A_minmax);
colorMap = turbo(256);
colormap(ax,colorMap);
CAminPlot = min(C_A_minmax);
CAmaxPlot = max(C_A_minmax);
if CAmaxPlot > CAminPlot
    normalizedCA = (C_A_minmax-CAminPlot)/(CAmaxPlot-CAminPlot);
else
    normalizedCA = 0.5*ones(size(C_A_minmax));
end
colorIndex = 1 + round(255*normalizedCA);
caseColors = colorMap(colorIndex,:);
negativeTolerance = 1e-8;
firstBadCase = find(any(f_dj_minmax<-negativeTolerance,1),1,'first');
for j = 1:nCases
    if isempty(firstBadCase)||j~=firstBadCase
        plot(ax,eta_dj_minmax(1:100:end,j),u_U_dj_minmax(1:100:end,j),'Color',caseColors(j,:),'LineWidth',0.75);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),u_U_dj_minmax(:,firstBadCase),'k-','LineWidth',1.5);
    hLeg = legend(ax,hBad,sprintf('$C_{A}^{*}\\approx%.3f$',C_A_minmax(firstBadCase)),...
            'Interpreter','latex','FontSize',9,'Location','southeast','Box','off');
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.6 1.2]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 9;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
text(-0.24,1.08,'(a)','Units','normalized','FontSize',10);
%% Radial velocity
ax = axes('Position',[0.375 0.20 0.21 0.70]);
hold(ax,'on');
nCases = numel(C_A_minmax);
colorMap = turbo(256);
colormap(ax,colorMap);
CAminPlot = min(C_A_minmax);
CAmaxPlot = max(C_A_minmax);
if CAmaxPlot > CAminPlot
    normalizedCA = (C_A_minmax-CAminPlot)/(CAmaxPlot-CAminPlot);
else
    normalizedCA = 0.5*ones(size(C_A_minmax));
end
colorIndex = 1 + round(255*normalizedCA);
caseColors = colorMap(colorIndex,:);
negativeTolerance = 1e-8;
firstBadCase = find(any(f_dj_minmax<-negativeTolerance,1),1,'first');
for j = 1:nCases
    if isempty(firstBadCase)||j~=firstBadCase
        plot(ax,eta_dj_minmax(1:100:end,j),v_U_dj_minmax(1:100:end,j),'Color',caseColors(j,:),'LineWidth',0.75);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),v_U_dj_minmax(:,firstBadCase),'k-','LineWidth',1.5);
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.2 0.024]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 9;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
text(-0.24,1.08,'(b)','Units','normalized','FontSize',10);
%% Reynolds stress
ax = axes('Position',[0.675 0.20 0.21 0.70]);
hold(ax,'on');
nCases = numel(C_A_minmax);
colorMap = turbo(256);
colormap(ax,colorMap);
CAminPlot = min(C_A_minmax);
CAmaxPlot = max(C_A_minmax);
if CAmaxPlot > CAminPlot
    normalizedCA = (C_A_minmax-CAminPlot)/(CAmaxPlot-CAminPlot);
else
    normalizedCA = 0.5*ones(size(C_A_minmax));
end
colorIndex = 1 + round(255*normalizedCA);
caseColors = colorMap(colorIndex,:);
negativeTolerance = 1e-8;
firstBadCase = find(any(f_dj_minmax<-negativeTolerance,1),1,'first');
for j = 1:nCases
    if isempty(firstBadCase)||j~=firstBadCase
        plot(ax,eta_dj_minmax(1:100:end,j),upvp_U2_dj_minmax(1:100:end,j),'Color',caseColors(j,:),'LineWidth',0.75);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),upvp_U2_dj_minmax(:,firstBadCase),'k-','LineWidth',1.5);
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.05 0.08]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 9;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
cb = colorbar(ax,'eastoutside');
cb.Label.String = '$C_{A}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontName = 'Times New Roman';
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
cb.FontSize = 9;
ax.Position = [0.675 0.20 0.21 0.70];
cb.Position = [0.90 0.20 0.013 0.70];
text(-0.24,1.08,'(c)','Units','normalized','FontSize',10);
hLeg.Position = hLeg.Position + [-0.025 -0.045 0 0]; % clear of the curves
exportgraphics(gcf,'combined_C_Av_dec.eps','ContentType','vector');
%% Contour generation
%% Contour projection calculations
z_plot_min = r_min;
z_plot_max = 2.0;
nz_plot = 400;
nr_plot = 300;
zv = linspace(z_plot_min,z_plot_max,nz_plot);
rv = linspace(0,0.3,nr_plot);
[Z,R] = meshgrid(zv,rv);
ETA = R./Z;
u_eta = interp1(eta_dj,u_U_dj,ETA,'pchip',0);
v_eta = interp1(eta_dj,v_U_dj,ETA,'pchip',0);
uv_eta = interp1(eta_dj,upvp_U2_dj,ETA,'pchip',0);
Uc = Z./(C_A*(69-14));
U_half = Uc.*u_eta;
V_half = Uc.*v_eta;
UV_half = (Uc.^2).*uv_eta;
R_neg = -flipud(R(2:end,:));
Z_neg = flipud(Z(2:end,:));
U_neg = flipud(U_half(2:end,:));
V_neg = flipud(V_half(2:end,:));
UV_neg = flipud(UV_half(2:end,:));
R_full2 = [R_neg;R];
Z_full2 = [Z_neg;Z];
U_full2 = [U_neg;U_half];
V_full2 = [V_neg;V_half];
UV_full2 = [UV_neg;UV_half];
Umax_z = max(U_full2,[],1);
Umax_z(Umax_z==0) = 1;
U_plot = U_full2./Umax_z;
Vmax_z = max(abs(V_full2),[],1);
Vmax_z(Vmax_z==0) = 1;
V_plot = V_full2./Vmax_z;
UVmax_z = max(abs(UV_full2),[],1);
UVmax_z(UVmax_z==0) = 1;
UV_plot = UV_full2./UVmax_z;
U_plot(~isfinite(U_plot)) = 0;
V_plot(~isfinite(V_plot)) = 0;
UV_plot(~isfinite(UV_plot)) = 0;
%% Contour plotting
%% Axial Velocity Contour
figure('Units','inches','Position',[1 1 3.4 2.6]);
contourf(Z_full2,R_full2,U_plot,10,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
set(gca,'FontSize',9,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([0 1]);
%% Radial Velocity Contour
figure('Units','inches','Position',[1 1 3.4 2.6]);
levV = linspace(-1,1,31);
contourf(Z_full2,R_full2,V_plot,levV,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
set(gca,'FontSize',9,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([-1 1]);
%% Reynolds Stress Contour
figure('Units','inches','Position',[1 1 3.4 2.6]);
levUV = linspace(-1,1,31);
contourf(Z_full2,R_full2,UV_plot,levUV,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
set(gca,'FontSize',9,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([-1 1]);
%% Fig. 2: eigenvalue of the decelerating jet
C_As = 2.0273;                               % eigenvalue
C_A = [1.80:0.02:2.02, C_As, 2.04:0.02:2.14, 2.15, 2.16:0.02:2.20];
eta = deta:deta:0.4;                         % far enough out for the tail to settle
%% Solutions (one column for each C_A)
f = ones(length(eta),length(C_A));
for j = 1:length(C_A)
    [~,y] = ode15s(@(eta,y) deceleratingJetRHS(eta,y,C_A(j),C_m,r_min), ...
        eta, [F0_dj; Fp0_dj; Fpp0_dj], odeOpts);
    F(j) = y(end,1);
    f(:,j) = y(:,2)./eta(:);
end
%% Tail amplitude, Eq. (18)
K = f(end,:).*exp(C_A*eta(end)^2./(6*F));
%% Color definition
cBlue = [86 180 233]/255;                    % Sky blue
cRed  = [213 94 0]/255;                      % Vermilion
cGray = [0.6 0.6 0.6];
%% Figure
figure('Units','inches','Position',[1 1 5.6 2.6],'Color','w');
%% (a) Axial velocity near the edge
axes('Position',[0.11 0.17 0.37 0.72]);
plot([0 0.4],[0 0],'Color',cGray); hold on;
plot(eta,f(:,abs(C_A-1.90)<1e-6),'--','Color',cBlue,'LineWidth',1.5);
plot(eta,f(:,abs(C_A-C_As)<1e-6),'k-','LineWidth',1.5);
plot(eta,f(:,abs(C_A-2.15)<1e-6),'-.','Color',cRed,'LineWidth',1.5);
plot(2.79*C_m^(2/3),0,'ko','MarkerFaceColor','k','MarkerSize',4);
text(0.226,0.075,'$C_A^\ast=2.027$','FontSize',8);
text(0.226,0.067,'sharp edge','FontSize',8);
text(0.243,0.034,'$C_A=1.90$','FontSize',8);
text(0.243,0.026,'Gaussian tail','FontSize',8);
text(0.232,-0.017,'$C_A=2.15$','FontSize',8);
text(0.232,-0.025,'reversal','FontSize',8);
plot([0.1835 0.224],[f(18350,abs(C_A-C_As)<1e-6) 0.066],'Color',cGray);
plot([0.238 0.248],[f(23800,abs(C_A-1.90)<1e-6) 0.022],'Color',cGray);
plot([0.209 0.230],[f(20900,abs(C_A-2.15)<1e-6) -0.019],'Color',cGray);
xlabel('$\eta$'); ylabel('$f(\eta)$');
xlim([0.14 0.30]); ylim([-0.036 0.09]);
box on; set(gca,'FontSize',9);
text(-0.24,1.09,'(a)','Units','normalized','FontSize',10);
%% (b) Tail amplitude
axes('Position',[0.61 0.17 0.37 0.72]);
plot([1.8 2.2],[0 0],'Color',cGray); hold on;
plot(C_A(C_A<=C_As),K(C_A<=C_As),'--','Color',cBlue,'LineWidth',1.5);
plot(C_A(C_A>=C_As),K(C_A>=C_As),'-.','Color',cRed,'LineWidth',1.5);
plot([C_As 2.055],[0 0.12],'Color',cGray);
plot(C_As,0,'ko','MarkerFaceColor','k','MarkerSize',4);
text(2.05,0.15,'$C_A^\ast=2.027$','FontSize',8);
text(1.81,0.085,'ambient must','FontSize',8);
text(1.81,0.030,'already move','FontSize',8);
text(1.99,-0.28,'flow reverses','FontSize',8);
xlabel('$C_A$'); ylabel('tail amplitude, $K$');
xlim([1.8 2.2]); ylim([-0.5 0.35]);
box on; set(gca,'FontSize',9);
text(-0.24,1.09,'(b)','Units','normalized','FontSize',10);
%% Save
exportgraphics(gcf,'C_A_eigenvalue.eps','ContentType','vector');
%% Fig. S1: fit of C_A and t_0 to the DNS centerline velocity
% Needs Data_figure_2b.txt from the open data of Shin et al. (2017),
% https://doi.org/10.7488/ds/2107. Please do not add this file to GitHub (CC BY-NC-ND).
%% DNS data: 14 axial positions, 280 times each
A = load('Data_figure_2b.txt');
t = A(1:280,1);                              % t*U_0/D
G = reshape(A(1:14*280,2),280,14);           % u_c*(t-14)/(z-z_0), one column per position
G = G./(t-14);                               % u_c/(z-z_0)
G = G(t>=22,:); t = t(t>=22);                % plotted times
Gf = G(t>=40,:); tf = t(t>=40);              % fitted times
%% For each C_A, find the best t_0 and the rms deviation from Eq. (9)
C_A = 1.7:0.005:2.6;
for i = 1:length(C_A)
    a = C_A(i)*Gf.*tf - 1;                   % deviation = a - b*t_0
    b = C_A(i)*Gf;
    t0(i) = sum(sum(a.*b))/sum(sum(b.^2));   % least squares
    rms_dev(i) = 100*sqrt(mean(mean((a - b*t0(i)).^2)));
end
C_As = 2.0273;                               % eigenvalue
t0s = interp1(C_A,t0,C_As); t0r = interp1(C_A,t0,2.2);
fprintf('t_0 = %.1f for C_A*, %.1f for C_A = 2.2\n',t0s,t0r);
fprintf('Best fit: C_A = %.2f, t_0 = %.1f\n',C_A(rms_dev==min(rms_dev)),t0(rms_dev==min(rms_dev)));
%% Color definition
cBlue = [86 180 233]/255;                    % Sky blue
cRed  = [213 94 0]/255;                      % Vermilion
cGray = [0.78 0.78 0.78];
%% Figure
figure('Units','inches','Position',[1 1 5.6 2.6],'Color','w');
%% (a) Centerline velocity
axes('Position',[0.11 0.17 0.37 0.72]);
h = plot(t,1./G,'Color',cGray,'LineWidth',0.5); hold on;
h1 = plot(t,1./mean(G,2),'k-','LineWidth',1.5);
h2 = plot([22 69],2.2*([22 69]-t0r),'--','Color',cRed,'LineWidth',1.5);
h3 = plot([22 69],C_As*([22 69]-t0s),'-','Color',cBlue,'LineWidth',1.5);
plot([40 40],[0 95],'k:');
text(41,8,'fit $\rightarrow$','FontSize',8);
xlabel('$tU_0/D$'); ylabel('$(z-z_0)U_0/(\overline{u}_cD)$');
xlim([22 69]); ylim([0 190]);
box on; set(gca,'FontSize',9,'YTick',0:50:150);
legend([h2 h3 h1 h(1)],{sprintf('$C_A=2.2$, $t_0=%.1fD/U_0$',t0r), ...
    sprintf('$C_A=C_A^\\ast$, $t_0=%.1fD/U_0$',t0s),'DNS, mean','DNS, each position'}, ...
    'Interpreter','latex','FontSize',7,'Location','northwest','Box','off','Color','none');
text(-0.24,1.09,'(a)','Units','normalized','FontSize',10);
%% (b) Deviation of the fit
axes('Position',[0.61 0.17 0.37 0.72]);
fill([1.9 2.2 2.2 1.9],[9.8 9.8 11.6 11.6],[0.92 0.92 0.92],'EdgeColor','none'); hold on;
plot(C_A,rms_dev,'k-','LineWidth',1.5);
plot(C_As,interp1(C_A,rms_dev,C_As),'o','Color',cBlue,'MarkerFaceColor',cBlue,'MarkerSize',5);
plot(2.2,interp1(C_A,rms_dev,2.2),'s','Color',cRed,'MarkerFaceColor',cRed,'MarkerSize',5);
text(1.93,10.07,'$C_A^\ast$','FontSize',8);
text(2.22,10.1,'reported','FontSize',8);
text(2.05,11.38,'range of','FontSize',8,'HorizontalAlignment','center');
text(2.05,11.24,'fits','FontSize',8,'HorizontalAlignment','center');
xlabel('$C_A$'); ylabel('rms deviation (\%)');
xlim([1.7 2.6]); ylim([9.8 11.6]);
box on; set(gca,'FontSize',9,'Layer','top','YTick',10:0.5:11.5);
text(-0.24,1.09,'(b)','Units','normalized','FontSize',10);
%% Save
exportgraphics(gcf,'C_A_refit.eps','ContentType','vector');
%% The ODE functions
function dydeta = steadyJetRHS(eta,y,C_m,Re_c)
F = y(1);
Fp = y(2);
Fpp = y(3);

S = Fpp/eta - Fp/eta^2;
Fppp = ((F*Fp/eta^2) - (Fp^2/eta) - (F*Fpp/eta) + ...
    (3*C_m^2*abs(S)*S)) / max(2*C_m^2*abs(S),1e-6);

dydeta = [Fp; Fpp; Fppp];
end

function dydeta = deceleratingJetRHS(eta,y,C_A,C_m,r_min)
etaEff = max(eta,r_min);
F = y(1);
Fp = y(2);
Fpp = y(3);

S = Fpp/etaEff - Fp/etaEff^2;
Fppp = ((3*F*Fp/etaEff^2) + (Fp^2/etaEff) - (3*F*Fpp/etaEff) - (C_A*Fp) + ...
    (3*C_m^2*abs(S)*S)) / max(2*C_m^2*abs(S),1e-6);

dydeta = [Fp; Fpp; Fppp];
end
%% End of MATLAB code