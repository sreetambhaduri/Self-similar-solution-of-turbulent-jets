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
C_m = 0.022; % Pope (2000)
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
%% DNS data Cater
eta_uc_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',18,'A2:A21');
uc_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',18,'B2:B21');
eta_upxupx_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',19,'A2:A21');
upxupx_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',19,'B2:B21');
eta_upxupr_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',20,'A2:A21');
upxupr_dns_cater = xlsread('Validation_data_BCPGZ.xlsx',20,'B2:B21');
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
%% DNS data Boree
eta_uc_dns_boree = xlsread('Validation_data_BCPGZ.xlsx',17,'A2:A20');
uc_dns_boree = xlsread('Validation_data_BCPGZ.xlsx',17,'B2:B20');
%% DNS data Nottale
eta_uc_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',12,'A2:A35');
uc_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',12,'B2:B35');
eta_ur_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',13,'A2:A32');
ur_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',13,'B2:B32');
eta_upxupr_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',11,'A2:A51');
upxupr_dns_nottale = xlsread('Validation_data_BCPGZ.xlsx',11,'B2:B51');
%% DNS data Lumley
eta_uc_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',14,'A2:A27');
uc_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',14,'B2:B27');
eta_ur_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',15,'A2:A27');
ur_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',15,'B2:B27');
eta_upxupr_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',16,'A2:A42');
upxupr_dns_lumley = xlsread('Validation_data_BCPGZ.xlsx',16,'B2:B42');
%% Time constant
for i = 1:length(invC_A1)
    t_tauv(i) = (t_tau1(i)+t_tau2(i)+t_tau3(i)+t_tau4(i)+t_tau5(i)+t_tau6(i)+t_tau7(i)+t_tau8(i)+t_tau9(i))/9;
    invC_Av(i) = (invC_A1(i)+invC_A2(i)+invC_A3(i)+invC_A4(i)+invC_A5(i)+invC_A6(i)+invC_A7(i)+invC_A8(i)+invC_A9(i))/9;
end
C_Amax = 4;
C_Amin = 1;
C_A = 2.027; % Satisfying the admissibility limit if C_A, Shin et al.(2017) C_A = 2.17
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
%% Steady jet
i = 1;
while eta_fj(i) < eta_max_fj
    F_fj(i+1) = F_fj(i) + deta*Fp_fj(i);
    Fp_fj(i+1) = Fp_fj(i) + deta*Fpp_fj(i);
    Fpp_fj(i+1) = Fpp_fj(i) + deta*Fppp_fj(i);
    eta_fj(i+1) = eta_fj(i) + deta;
    S_fj(i) = (Fpp_fj(i)/eta_fj(i)) - (Fp_fj(i)/eta_fj(i)^2);
    Fppp_fj(i+1) = ((F_fj(i)*Fp_fj(i)/eta_fj(i)^2) - (Fp_fj(i)^2/eta_fj(i)) - (F_fj(i)*Fpp_fj(i)/eta_fj(i))...
                + (3*C_m^2*abs(S_fj(i))*S_fj(i)) + (S_fj(i)/Re_c))/((1/Re_c) + 2*C_m^2*abs(S_fj(i)));
    i = i+1;
end
%% Decelerating jet
i = 1;
while eta_dj(i) < eta_max_dj
    F_dj(i+1) = F_dj(i) + deta*Fp_dj(i);
    Fp_dj(i+1) = Fp_dj(i) + deta*Fpp_dj(i);
    Fpp_dj(i+1) = Fpp_dj(i) + deta*Fppp_dj(i);
    eta_dj(i+1) = eta_dj(i) + deta;
    S_dj(i) = (Fpp_dj(i)/eta_dj(i)) - (Fp_dj(i)/eta_dj(i)^2);
    Fppp_dj(i+1) = ((3*F_dj(i)*Fp_dj(i)/eta_dj(i)^2) + (Fp_dj(i)^2/eta_dj(i)) - (3*F_dj(i)*Fpp_dj(i)/eta_dj(i))...
                - (C_A*Fp_dj(i)) + (3*C_m^2*abs(S_dj(i))*S_dj(i)))/max((2*C_m^2*abs(S_dj(i))),r_min);
    i = i+1;
end
%% Decelerating jet varying C_A
nCases = length(C_A_minmax);
etaStart = eta_dj_minmax(1,1);
nSteps = ceil((eta_max_dj - etaStart)/deta);
updateEvery = max(1,ceil(nSteps/100));
hWait = waitbar(0,'Starting calculations...','Name','Decelerating jet progress');
set(findall(hWait,'Type','text'),'Interpreter','none');
for j = 1:length(C_A_minmax)
    i = 1;
    while eta_dj_minmax(i,j) < eta_max_dj
        F_dj_minmax(i+1,j) = F_dj_minmax(i,j) + deta*Fp_dj_minmax(i,j);
        Fp_dj_minmax(i+1,j) = Fp_dj_minmax(i,j) + deta*Fpp_dj_minmax(i,j);
        Fpp_dj_minmax(i+1,j) = Fpp_dj_minmax(i,j) + deta*Fppp_dj_minmax(i,j);
        eta_dj_minmax(i+1,j) = eta_dj_minmax(i,j) + deta;
        S_dj_minmax(i,j) = (Fpp_dj_minmax(i,j)/eta_dj_minmax(i,j)) - (Fp_dj_minmax(i,j)/eta_dj_minmax(i,j)^2);
        Fppp_dj_minmax(i+1,j) = ((3*F_dj_minmax(i,j)*Fp_dj_minmax(i,j)/eta_dj_minmax(i,j)^2) + (Fp_dj_minmax(i,j)^2/eta_dj_minmax(i,j))...
                              - (3*F_dj_minmax(i,j)*Fpp_dj_minmax(i,j)/eta_dj_minmax(i,j)) - (C_A_minmax(1,j)*Fp_dj_minmax(i,j))...
                              + (3*C_m^2*abs(S_dj_minmax(i,j))*S_dj_minmax(i,j)))/max((2*C_m^2*abs(S_dj_minmax(i,j))),r_min);
        i = i+1;
        %% Updating calculation status to user with the waitbar
        if mod(i-1,updateEvery) == 0
            innerProgress = min((eta_dj_minmax(i,j)-etaStart)/(eta_max_dj-etaStart),1);
            totalProgress = ((j-1) + innerProgress)/nCases;
            waitbar(totalProgress,hWait,sprintf('Case %d of %d: %.0f%%',j,nCases,100*innerProgress));
            drawnow limitrate
        end
    end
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
if eta_uc_dns_shin(1) > 0
    eta_shin = [0;eta_uc_dns_shin];
    f_shin = [1;uc_dns_shin];
end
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
cNottale    = [0 158 115]/255;          % Bluish green
cSolution   = 'k';                      % Black
%% Axial velocity
figure();
scatter(eta_uc_dns_lumley,uc_dns_lumley,100,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
scatter(eta_uc_dns_boree,uc_dns_boree,100,'Marker','diamond','MarkerFaceColor',cBoree,'MarkerEdgeColor',cBoree);
hold on;
scatter(eta_uc_dns_cater,uc_dns_cater,100,'Marker','diamond','MarkerFaceColor',cCater,'MarkerEdgeColor',cCater);
hold on;
scatter(eta_uc_dns_shin,uc_dns_shin,100,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
scatter(eta_uc_dns_nottale,uc_dns_nottale,100,'Marker','square','MarkerFaceColor',cNottale,'MarkerEdgeColor',cNottale);
hold on;
plot(eta_fj,u_U_fj,'Color','r','LineWidth',2,'LineStyle','--');
hold on;
plot(eta_dj,u_U_dj,'Color','k','LineWidth',2);
x_common_uc = linspace(max(min(eta_uc_dns_shin_low),min(eta_uc_dns_shin_high)),...
        min(max(eta_uc_dns_shin_low),max(eta_uc_dns_shin_high)),300);
y_high_uc = interp1(eta_uc_dns_shin_high,uc_dns_shin_high,x_common_uc,'linear');
y_low_uc  = interp1(eta_uc_dns_shin_low,uc_dns_shin_low,x_common_uc,'linear');
fill([x_common_uc fliplr(x_common_uc)],[y_high_uc fliplr(y_low_uc)],'k','FaceAlpha',0.2,'EdgeColor','none');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
xlim([0 0.3]);
ylim([0 1.2]);
box on;
pbaspect([1 1 1]);
set(gca,'FontSize',24,'FontName','Times New Roman');
legend({'Panchapakesan and Lumley (1993)','Bor\''{e}e et al.(1996)','Cater and Soria (2002)','Shin et al.(2017)',...
    'Nottale and Lehner (2024)','Present solution: steady jet','Present solution: decelerating jet'},...
    'Interpreter','latex','FontSize',24,'FontName','Times New Roman','Location','northeastoutside');
%% Radial velocity
figure();
scatter(eta_ur_dns_lumley,ur_dns_lumley,100,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
scatter(eta_ur_dns_shin,ur_dns_shin,100,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
scatter(eta_ur_dns_nottale,ur_dns_nottale,100,'Marker','square','MarkerFaceColor',cNottale,'MarkerEdgeColor',cNottale);
hold on;
plot(eta_fj,v_U_fj,'Color','r','LineWidth',2,'LineStyle','--');
hold on;
plot(eta_dj,v_U_dj,'Color','k','LineWidth',2);
x_common_ur = linspace(max(min(eta_ur_dns_shin_low),min(eta_ur_dns_shin_high)),min(max(eta_ur_dns_shin_low),max(eta_ur_dns_shin_high)),300);
y_high_ur = interp1(eta_ur_dns_shin_high,ur_dns_shin_high,x_common_ur,'linear');
y_low_ur  = interp1(eta_ur_dns_shin_low,ur_dns_shin_low,x_common_ur,'linear');
fill([x_common_ur fliplr(x_common_ur)],[y_high_ur fliplr(y_low_ur)],'k','FaceAlpha',0.2,'EdgeColor','none');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
xlim([0 0.3]);
ylim([-0.1 0.02]);
box on;
pbaspect([1 1 1]);
set(gca,'FontSize',24,'FontName','Times New Roman');
yline(0,'LineStyle','-.','Color','k','LineWidth',1.5,'HandleVisibility','off');
legend({'Panchapakesan and Lumley (1993)','Shin et al.(2017)','Nottale and Lehner (2024)',...
    'Present solution: steady jet','Present solution: decelerating jet'},...
    'FontSize',24,'FontName','Times New Roman','Location','northeastoutside');
%% Reynolds stress
figure();
scatter(eta_upxupr_dns_lumley,upxupr_dns_lumley,100,'Marker','diamond','MarkerFaceColor',cLumley,'MarkerEdgeColor',cLumley);
hold on;
scatter(eta_upxupr_dns_cater,upxupr_dns_cater,100,'Marker','diamond','MarkerFaceColor',cCater,'MarkerEdgeColor',cCater);
hold on;
scatter(eta_upxupr_dns_shin,upxupr_dns_shin,100,'Marker','square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
hold on;
scatter(eta_upxupr_dns_nottale,upxupr_dns_nottale,100,'Marker','square','MarkerFaceColor',cNottale,'MarkerEdgeColor',cNottale);
hold on;
plot(eta_fj,upvp_U2_fj,'Color','r','LineWidth',2,'LineStyle','--');
hold on;
plot(eta_dj,upvp_U2_dj,'Color','k','LineWidth',2);
x_common_upxupr = linspace(max(min(eta_upxupr_dns_shin_low),min(eta_upxupr_dns_shin_high)),min(max(eta_upxupr_dns_shin_low),max(eta_upxupr_dns_shin_high)),300);
y_high_upxupr = interp1(eta_upxupr_dns_shin_high,upxupr_dns_shin_high,x_common_upxupr,'linear');
y_low_upxupr  = interp1(eta_upxupr_dns_shin_low,upxupr_dns_shin_low,x_common_upxupr,'linear');
fill([x_common_upxupr fliplr(x_common_upxupr)],[y_high_upxupr fliplr(y_low_upxupr)],'k','FaceAlpha',0.2,'EdgeColor','none');
xlabel('$\eta$','Interpreter','latex');
ylabel('$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
xlim([0 0.3]);
ylim([0 0.04]);
box on;
pbaspect([1 1 1]);
set(gca,'FontSize',24,'FontName','Times New Roman');
legend({'Panchapakesan and Lumley (1993)','Cater and Soria (2002)','Shin et al.(2017)','Nottale and Lehner (2024)',...
    'Present solution: steady jet','Present solution: decelerating jet'},...
    'FontSize',24,'FontName','Times New Roman','Location','northeastoutside');
%% Axial velocity asymptote match
figure();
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
set(gca,'FontSize',24,'FontName','Times New Roman');
legend({'Present solution: decelerating jet','Far-field asymptote'},...
    'FontSize',24,'FontName','Times New Roman','Location','northeastoutside');
%% C_A
figure();
hold on;
h1 = scatter(eta_shin,C_A_shin,100,'square','MarkerFaceColor',cShin,'MarkerEdgeColor',cShin);
h2 = plot([0 0.3],C_A_shin_t(1)*[1 1],'--','Color',cShin,'LineWidth',2);
h3 = plot(eta_dj,C_A_bhaduri,'k-','LineWidth',2);
h4 = plot([0 0.3],C_A_bhaduri_t(1)*[1 1],'k--','LineWidth',2);
xlabel('$\eta$','Interpreter','latex');
ylabel('$M/(\overline{u}_{c}Q)$','Interpreter','latex');
xlim([0 0.3]);
ylim([0 1.2]);
box on;
pbaspect([1 1 1]);
set(gca,'FontSize',24,'FontName','Times New Roman');
legend([h1 h2 h3 h4],{'DNS. Shin et al. (2017)','reported fit to $C_{A}/4 = 0.5435$',...
       'present solution','present solution. $C_{A}^{*}/4 = 0.507$'},...
       'Interpreter','latex','FontSize',24,'FontName','Times New Roman','Location','northeastoutside');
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
figure();
ax = gca;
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
        plot(ax,eta_dj_minmax(:,j),u_U_dj_minmax(:,j),'Color',caseColors(j,:),'LineWidth',2);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),u_U_dj_minmax(:,firstBadCase),'k-','LineWidth',3);
    legend(ax,hBad,sprintf('Eigen value: $C_{A}^{*}\\approx%.4f$',C_A_minmax(firstBadCase)),...
            'Interpreter','latex','FontSize',24,'Location','northoutside');
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.6 1.2]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 24;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
cb = colorbar(ax,'eastoutside');
cb.Label.String = '$C_{A}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontName = 'Times New Roman';
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
cb.FontSize = 24;
%% Radial velocity
figure();
ax = gca;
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
        plot(ax,eta_dj_minmax(:,j),v_U_dj_minmax(:,j),'Color',caseColors(j,:),'LineWidth',2);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),v_U_dj_minmax(:,firstBadCase),'k-','LineWidth',3);
    legend(ax,hBad,sprintf('Eigen value: $C_{A}^{*}\\approx%.4f$',C_A_minmax(firstBadCase)),...
            'Interpreter','latex','Location','northoutside','FontSize',24);
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.2 0.024]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 24;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
cb = colorbar(ax,'eastoutside');
cb.Label.String = '$C_{A}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontName = 'Times New Roman';
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
cb.FontSize = 24;
%% Reynolds stress
figure();
ax = gca;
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
        plot(ax,eta_dj_minmax(:,j),upvp_U2_dj_minmax(:,j),'Color',caseColors(j,:),'LineWidth',2);
    end
end
if ~isempty(firstBadCase)
    hBad = plot(ax,eta_dj_minmax(:,firstBadCase),upvp_U2_dj_minmax(:,firstBadCase),'k-','LineWidth',3);
    legend(ax,hBad,sprintf('Eigen value: $C_{A}^{*}\\approx%.4f$',C_A_minmax(firstBadCase)),...
            'Interpreter','latex','Location','northoutside','FontSize',24);
end
xlabel(ax,'$\eta$','Interpreter','latex');
ylabel(ax,'$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
xlim(ax,[0 0.3]);
ylim(ax,[-0.05 0.08]);
box(ax,'on');
pbaspect(ax,[1 1 1]);
ax.FontSize = 24;
ax.FontName = 'Times New Roman';
caxis(ax,[CAminPlot CAmaxPlot]);
cb = colorbar(ax,'eastoutside');
cb.Label.String = '$C_{A}$';
cb.Label.Interpreter = 'latex';
cb.Label.FontName = 'Times New Roman';
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
cb.FontSize = 24;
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
figure();
contourf(Z_full2,R_full2,U_plot,10,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{u}/\overline{u}_{c}$','Interpreter','latex');
set(gca,'FontSize',24,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([0 1]);
%% Radial Velocity Contour
figure();
levV = linspace(-1,1,31);
contourf(Z_full2,R_full2,V_plot,levV,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{v}/\overline{u}_{c}$','Interpreter','latex');
set(gca,'FontSize',24,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([-1 1]);
%% Reynolds Stress Contour
figure();
levUV = linspace(-1,1,31);
contourf(Z_full2,R_full2,UV_plot,levUV,'LineColor','none');
colormap('viridis_white');
cb = colorbar;
cb.TickLabelInterpreter = 'latex';
cb.FontName = 'Times New Roman';
xlabel('$z-z_{0}$','Interpreter','latex');
ylabel('$r$','Interpreter','latex');
title('$\overline{u''v''}/\overline{u}_{c}^{2}$','Interpreter','latex');
set(gca,'FontSize',24,'FontName','Times New Roman');
box on;
xlim([0 1]);
ylim([-0.3 0.3]);
axis normal;
pbaspect([1.2 1 1]);
caxis([-1 1]);
%% End of MATLAB code