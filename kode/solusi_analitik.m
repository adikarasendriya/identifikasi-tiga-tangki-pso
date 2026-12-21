%SOLUSI_ANALITIK Solusi analitik (Lagrange/KKT) dan solusi grafis masalah pompa.
%   Jalankan pertama kali dari folder kode/. Hasil: solusi_analitik.mat dan
%   ../hasil/solusi_grafis.png.

clear; close all;

%% 1. Solusi analitik
% Dari tinggi_tunak: h2 = a*S^2, h3 = h2 + b*q1^2, h1 = h3 + b*q1^2 [cm] dengan
% S = q1 + q2, sehingga P sebanding dengan a*S^3 + 2*b*q1^3. Jika hanya kendala
% h3 >= 30 yang aktif, syarat Lagrange grad P = lambda * grad h3 memberi
% q1*(2*q1 - S) = 0. Akar q1 = 0 adalah maksimum P di sepanjang kurva h3 = 30,
% jadi minimumnya q1 = S/2, yaitu q1 = q2 = q, lalu h3 = (4a + b)*q^2 = 30.
g = 9.81;  Phi = 5e-5;  mu32 = 0.5;  mu20 = 0.675;
k = 100*(1e-6)^2/(2*g*Phi^2);       % h [cm] = k*(q [mL/s] / mu)^2
a = k/mu20^2;
b = k/mu32^2;
q_opt = sqrt(30/(4*a + b))*[1, 1];
h_opt = tinggi_tunak(q_opt);
P_opt = objektif(q_opt);
c_opt = kendala(q_opt);

fprintf('Solusi analitik: q1 = q2 = %.3f mL/s, P = %.3f mW\n', q_opt(1), P_opt);
fprintf('  h = [%.2f %.2f %.2f] cm\n', h_opt);
fprintf('  kendala: 30 - h3 = %.1e (aktif), h1 - 62 = %.2f (tidak aktif), debit di dalam batas 0-120\n', c_opt);
q_kkt2 = [0, sqrt(30/a)];           % akar q1 = 0: titik KKT kedua, bukan minimum
fprintf('Titik KKT kedua: q = [%.2f %.2f] mL/s, P = %.2f mW (lebih besar, bukan minimum)\n', ...
        q_kkt2, objektif(q_kkt2));

%% 2. Cek minimum global dengan grid (langkah 0,1 mL/s), karena daerah layak tidak konveks
[Q1, Q2] = meshgrid(0:0.1:120);
Qv = [Q1(:), Q2(:)];
Pv = objektif(Qv);
Pv(any(kendala(Qv) > 0, 2)) = Inf;  % titik yang melanggar kendala dibuang
[P_grid, ig] = min(Pv);
fprintf('Cek grid 0,1 mL/s: q = [%.1f %.1f] mL/s, P = %.3f mW\n', Qv(ig,:), P_grid);

save('solusi_analitik.mat', 'q_opt', 'h_opt', 'P_opt');

%% 3. Solusi grafis (kontur P dan batas kendala)
if ~isfolder('../hasil'), mkdir('../hasil'); end
[Q1, Q2] = meshgrid(linspace(0, 120, 241));
Qv = [Q1(:), Q2(:)];
Pg = reshape(objektif(Qv), size(Q1));
Cg = kendala(Qv);
C1 = reshape(Cg(:,1), size(Q1));
C2 = reshape(Cg(:,2), size(Q1));

fig = figure('Name', 'Solusi grafis');
if isprop(fig, 'Theme'), fig.Theme = 'light'; end   % tema terang (R2025a ke atas): garis hitam tetap terlihat
[cc, gp] = contour(Q1, Q2, Pg, [50 100 200 300 500 800 1200], 'LineColor', [0.5 0.5 0.5]);
clabel(cc, gp);
hold on;
[~, g1] = contour(Q1, Q2, C1, [0 0], 'r', 'LineWidth', 2);
[~, g2] = contour(Q1, Q2, C2, [0 0], 'b', 'LineWidth', 2);
g3 = plot(q_opt(1), q_opt(2), 'kp', 'MarkerSize', 16, 'MarkerFaceColor', 'y');
axis equal; xlim([0 120]); ylim([0 120]); grid on;
xlabel('q_1 [mL/s]'); ylabel('q_2 [mL/s]');
legend([gp, g1, g2, g3], {'kontur daya P [mW]', 'h_3 = 30 cm (target)', ...
       'h_1 = 62 cm (meluap)', 'optimum'}, 'Location', 'northeast');
title('Daerah layak ada di antara kurva merah dan biru');
saveas(gcf, '../hasil/solusi_grafis.png');
