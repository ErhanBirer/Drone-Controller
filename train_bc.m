%% init_adaptive_residual_nn.m — Adaptif Rezidüel NN Başlangıç Parametreleri
%  Ek Toolbox GEREKTİRMEZ. Çıktı: adaptive_res_nn_params.mat
clear; clc; rng(42);

% --- 1. F450 X-Quadcopter Parametreleri (ENU Z-Yukarı) ---
m   = 1.2;      % Kütle [kg]
g   = 9.81;     % Yerçekimi ivmesi [m/s^2]
Ixx = 0.014;    % Roll atalet momenti [kg*m^2]
Iyy = 0.014;    % Pitch atalet momenti [kg*m^2]
Izz = 0.025;    % Yaw atalet momenti [kg*m^2]

% Doğrusal durum-uzayı matrisleri
A = zeros(12, 12);
A(1:3, 4:6)   = eye(3);
A(4, 8)       =  g;
A(5, 7)       = -g;
A(7:9, 10:12) = eye(3);

B = zeros(12, 4);
B(6, 1)  = 1 / m;
B(10, 2) = 1 / Ixx;
B(11, 3) = 1 / Iyy;
B(12, 4) = 1 / Izz;

% Bryson kuralı ile Q ve R
Q = diag([ ...
    1/0.5^2, 1/0.5^2, 1/0.5^2, ...
    1/1.5^2, 1/1.5^2, 1/1.5^2, ...
    1/deg2rad(20)^2, 1/deg2rad(20)^2, 1/deg2rad(25)^2, ...
    1/2.0^2, 1/2.0^2, 1/2.0^2 ]);
R = diag([1/6.0^2, 1/0.15^2, 1/0.15^2, 1/0.08^2]);

% Hamiltonian özvektör yöntemi ile LQR kazanç matrisi (4x12)
n = 12;
H = [A, -(B / R) * B'; -Q, -A'];
[V, D] = eig(H, 'vector');
neg_idx = find(real(D) < 0);
V_stable = V(:, neg_idx(1:n));
P = real(V_stable(n+1:2*n, :) / V_stable(1:n, :));
K_lqr = R \ (B' * P);

% --- 2. RBF (Radial Basis Function) Ağı Parametreleri ---
n_rbf = 16;                                     % Gizli katman nöron sayısı
centers = 0.8 * (2 * rand(8, n_rbf) - 1);       % 8 normalize hata için merkezler
widths  = 0.7 * ones(8, n_rbf);                 % Gauss genişlikleri (sigma)

% Kontrol ve NN sınırları
u_max  = [6.0; 0.15; 0.15; 0.08];               % [dU1, U2, U3, U4] toplam limit
nn_max = [2.5; 0.06; 0.06; 0.03];               % NN rezidüel katkı limiti

% Çevrimiçi adaptasyon ayarları
gamma  = 0.4;                                   % Öğrenme hızı
k_leak = 0.1;                                  % Sigma-modification (drift önleyici)
w_max  = 10.0;                                   % Ağırlık doyumu

save('adaptive_res_nn_params.mat', ...
    'K_lqr', 'centers', 'widths', 'u_max', 'nn_max', 'gamma', 'k_leak', 'w_max');
fprintf("Parametreler adaptive_res_nn_params.mat dosyasina kaydedildi.\n");