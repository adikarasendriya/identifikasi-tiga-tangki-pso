%MAIN_GA Optimasi debit pompa dengan Genetic Algorithm.
%   Bagian 1: satu run GA manual (kode biner dan Gray) + grafik konvergensi.
%   Bagian 2: 20 run GA manual untuk tiap kode. Bagian 3: 20 run fungsi ga
%   bawaan (Global Optimization Toolbox, dilewati jika tidak ada).
%   Butuh solusi_analitik.mat dari solusi_analitik.

clear;
load('solusi_analitik.mat');

lb = [0, 0];                        % batas debit [mL/s]
ub = [120, 120];

% Kendala diubah menjadi penalti (Rao 13.2.3): phi = P + r * jumlah(max(0, c)^2)
r   = 1000;                         % parameter penalti [mW/cm^2]
phi = @(q) objektif(q) + r*sum(max(0, kendala(q)).^2, 2);

% Parameter GA manual (Rao 13.2.5 langkah 1), pm = 1/panjang string = 1/20
opsi_biner = struct('nbit', 10, 'm', 50, 'pc', 0.9, 'pm', 0.05, 'imax', 100, ...
                    'sfmax', 0, 'elit', true, 'gray', false);
opsi_gray      = opsi_biner;
opsi_gray.gray = true;

if ~isfolder('../hasil'), mkdir('../hasil'); end

%% Bagian 1: satu run + grafik konvergensi
rng(10);
tic;
[q, ~, info] = ga_manual(phi, lb, ub, opsi_biner);
waktu = toc;
fprintf('GA manual, kode biner: q1 = %.3f, q2 = %.3f mL/s, P = %.3f mW, pelanggaran = %.4f cm\n', ...
        q, objektif(q), max([kendala(q), 0]));
fprintf('  evaluasi fungsi = %d, waktu = %.3f s, berhenti karena %s\n', info.nfe, waktu, info.alasan);

rng(10);
[q_g, ~, info_g] = ga_manual(phi, lb, ub, opsi_gray);
fprintf('GA manual, kode Gray : q1 = %.3f, q2 = %.3f mL/s, P = %.3f mW, pelanggaran = %.4f cm\n', ...
        q_g, objektif(q_g), max([kendala(q_g), 0]));
fprintf('(analitik: q1 = q2 = %.3f mL/s, P = %.3f mW)\n\n', q_opt(1), P_opt);

fig = figure('Name', 'Konvergensi GA manual');
if isprop(fig, 'Theme'), fig.Theme = 'light'; end   % tema terang (R2025a ke atas): garis hitam tetap terlihat
plot(1:info.generasi, info.riwayat_terbaik, 'b', 'LineWidth', 2); hold on;
plot(1:info_g.generasi, info_g.riwayat_terbaik, 'r', 'LineWidth', 2);
plot([1, max(info.generasi, info_g.generasi)], [P_opt, P_opt], 'k--');
ylim([0.99*P_opt, 1.15*P_opt]); grid on;
xlabel('generasi'); ylabel('\phi terbaik = P + penalti [mW]');
legend('kode biner', 'kode Gray', 'P optimum analitik');
title('Konvergensi GA manual');
saveas(gcf, '../hasil/konvergensi_ga_manual.png');

%% Bagian 2: 20 run untuk tiap kode
n_run = 20;
hasil_biner = zeros(n_run, 6);      % kolom: q1, q2, P, pelanggaran [cm], waktu [s], evaluasi fungsi
hasil_gray  = zeros(n_run, 6);
for k = 1:n_run
    rng(100 + k);
    tic;
    [qk, ~, info_k] = ga_manual(phi, lb, ub, opsi_biner);
    hasil_biner(k,:) = [qk, objektif(qk), max([kendala(qk), 0]), toc, info_k.nfe];

    rng(100 + k);
    tic;
    [qk, ~, info_k] = ga_manual(phi, lb, ub, opsi_gray);
    hasil_gray(k,:) = [qk, objektif(qk), max([kendala(qk), 0]), toc, info_k.nfe];
end

% Berhasil = daya paling banyak 1% di atas P optimum analitik
%            dan kendala terpenuhi (pelanggaran paling besar 0,1 cm)
berhasil_biner = hasil_biner(:,3) <= 1.01*P_opt & hasil_biner(:,4) <= 0.1;
berhasil_gray  = hasil_gray(:,3)  <= 1.01*P_opt & hasil_gray(:,4)  <= 0.1;
fprintf('GA manual kode biner, %d run: berhasil %d, median waktu %.3f s\n', ...
        n_run, sum(berhasil_biner), median(hasil_biner(:,5)));
fprintf('GA manual kode Gray,  %d run: berhasil %d, median waktu %.3f s\n', ...
        n_run, sum(berhasil_gray), median(hasil_gray(:,5)));
for k = find(~berhasil_biner)'
    fprintf('  run biner %2d gagal: q1 = %.3f, q2 = %.3f mL/s, P = %.3f mW (%+.2f%% dari optimum), pelanggaran = %.3f cm\n', ...
            k, hasil_biner(k,1:3), 100*(hasil_biner(k,3)/P_opt - 1), hasil_biner(k,4));
end
for k = find(~berhasil_gray)'
    fprintf('  run Gray  %2d gagal: q1 = %.3f, q2 = %.3f mL/s, P = %.3f mW (%+.2f%% dari optimum), pelanggaran = %.3f cm\n', ...
            k, hasil_gray(k,1:3), 100*(hasil_gray(k,3)/P_opt - 1), hasil_gray(k,4));
end

%% Bagian 3: fungsi ga bawaan, anggaran maksimum sama (50 individu, 100 generasi)
% Populasi awal acak seragam, agar tidak dibantu fmincon seperti pilihan bawaannya
hasil_bawaan = [];
try
    opsi_bawaan  = optimoptions('ga', 'PopulationSize', 50, 'MaxGenerations', 100, ...
                                'NonlinearConstraintAlgorithm', 'penalty', ...
                                'CreationFcn', 'gacreationuniform', 'Display', 'off');
    hasil_bawaan = zeros(n_run, 6);
    ga(@objektif, 2, [], [], [], [], lb, ub, @kendala, opsi_bawaan);   % pemanasan: panggilan pertama lebih lambat, tidak dicatat
    for k = 1:n_run
        rng(200 + k);
        tic;
        [qk, ~, ~, out_k] = ga(@objektif, 2, [], [], [], [], lb, ub, @kendala, opsi_bawaan);
        hasil_bawaan(k,:) = [qk, objektif(qk), max([kendala(qk), 0]), toc, out_k.funccount];
    end
    berhasil = hasil_bawaan(:,3) <= 1.01*P_opt & hasil_bawaan(:,4) <= 0.1;
    fprintf('ga bawaan, %d run: berhasil %d, median waktu %.3f s\n', ...
            n_run, sum(berhasil), median(hasil_bawaan(:,5)));
    for k = find(~berhasil)'
        fprintf('  run ga bawaan %2d gagal: q1 = %.3f, q2 = %.3f mL/s, P = %.3f mW (%+.2f%% dari optimum), pelanggaran = %.3f cm\n', ...
                k, hasil_bawaan(k,1:3), 100*(hasil_bawaan(k,3)/P_opt - 1), hasil_bawaan(k,4));
    end
catch err
    hasil_bawaan = [];
    fprintf('ga bawaan dilewati (%s)\n', err.message);
end

save('hasil_ga.mat', 'hasil_biner', 'hasil_gray', 'hasil_bawaan', 'opsi_biner', 'r', 'info', 'info_g');
