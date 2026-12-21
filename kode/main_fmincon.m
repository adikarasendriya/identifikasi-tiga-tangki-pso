%MAIN_FMINCON Optimasi debit pompa dengan fmincon (Optimization Toolbox).
%   Bagian 1: satu run dengan tampilan iterasi. Bagian 2: 20 run dari titik
%   awal acak. Butuh solusi_analitik.mat dari solusi_analitik.

clear;
load('solusi_analitik.mat');

lb = [0, 0];                        % batas debit [mL/s]
ub = [120, 120];                    % 1,2e-4 m^3/s, Tabel I paper

%% Bagian 1: satu run dengan tampilan iterasi
q0 = [100, 10];
% Algoritma interior-point (bawaan fmincon) ditulis eksplisit agar tidak bergantung pada rilis MATLAB
[q, P, exitflag, output] = fmincon(@objektif, q0, [], [], [], [], lb, ub, @kendala, ...
                                   optimoptions('fmincon', 'Algorithm', 'interior-point', 'Display', 'iter'));
fprintf('\nfmincon dari q0 = [%.0f %.0f] mL/s:\n', q0);
fprintf('  q1 = %.3f, q2 = %.3f mL/s (analitik %.3f, %.3f)\n', q, q_opt);
fprintf('  P = %.3f mW (analitik %.3f), h = [%.2f %.2f %.2f] cm\n', P, P_opt, tinggi_tunak(q));
fprintf('  evaluasi fungsi = %d, exitflag = %d\n\n', output.funcCount, exitflag);

%% Bagian 2: 20 run dari titik awal acak
n_run = 20;
opsi  = optimoptions('fmincon', 'Algorithm', 'interior-point', 'Display', 'off');
rng(2);
Q0 = lb + (ub - lb).*rand(n_run, 2);

% Kolom: q1, q2, P, pelanggaran kendala [cm], waktu [s], evaluasi fungsi, exitflag
hasil_fmincon = zeros(n_run, 7);
for k = 1:n_run
    tic;
    [qk, Pk, flag_k, out_k] = fmincon(@objektif, Q0(k,:), [], [], [], [], lb, ub, @kendala, opsi);
    hasil_fmincon(k,:) = [qk, Pk, max([kendala(qk), 0]), toc, out_k.funcCount, flag_k];
end

% Berhasil = daya paling banyak 1% di atas P optimum analitik
%            dan kendala terpenuhi (pelanggaran paling besar 0,1 cm)
berhasil = hasil_fmincon(:,3) <= 1.01*P_opt & hasil_fmincon(:,4) <= 0.1;

fprintf(' run  titik awal q0  ->      q1       q2         P  evaluasi  berhasil\n');
for k = 1:n_run
    fprintf('%4d  [%5.1f %5.1f]  ->  %7.3f  %7.3f  %8.3f  %8d  %8d\n', ...
            k, Q0(k,:), hasil_fmincon(k,1:3), hasil_fmincon(k,6), berhasil(k));
end
fprintf('Berhasil: %d dari %d run, median waktu %.3f s per run\n', ...
        sum(berhasil), n_run, median(hasil_fmincon(:,5)));

save('hasil_fmincon.mat', 'Q0', 'hasil_fmincon');
