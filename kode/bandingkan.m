%BANDINGKAN Membandingkan solusi analitik, fmincon, GA manual, dan ga bawaan.
%   Jalankan setelah solusi_analitik, main_fmincon, dan main_ga. Hasil: tabel
%   di Command Window dan di ../hasil: perbandingan.csv, hasil_semua_run.png,
%   selisih_daya.png, perbandingan_metode.png, simulasi_optimal.png.

clear;
load('solusi_analitik.mat');
load('hasil_fmincon.mat');
load('hasil_ga.mat');

% Kolom tiap matriks hasil: q1, q2, P, pelanggaran [cm], waktu [s], evaluasi fungsi
nama    = {'fmincon', 'GA biner', 'GA Gray', 'ga bawaan'};
penanda = {'bo', 'r+', 'ms', 'gx'};
semua   = {hasil_fmincon(:,1:6), hasil_biner, hasil_gray, hasil_bawaan};
ada     = ~cellfun(@isempty, semua);    % ga bawaan kosong jika tidak dijalankan
nama    = nama(ada);
penanda = penanda(ada);
semua   = semua(ada);
nm      = numel(nama);

if ~isfolder('../hasil'), mkdir('../hasil'); end

%% 1. Tabel ringkasan
% q1, q2, P dari run terbaik, yaitu run dengan phi = P + r*pelanggaran^2 terkecil
ringkas = zeros(nm, 9);
selisih = cell(1, nm);                  % selisih P tiap run dari optimum [%]
for i = 1:nm
    H = semua{i};
    selisih{i} = 100*(H(:,3)/P_opt - 1);
    [~, ib] = min(H(:,3) + r*H(:,4).^2);
    berhasil = H(:,3) <= 1.01*P_opt & H(:,4) <= 0.1;
    ringkas(i,:) = [H(ib,1:3), mean(selisih{i}), max(H(:,4)), sum(berhasil), ...
                    size(H,1), median(H(:,5)), mean(H(:,6))];   % waktu: median, tidak terseret run yang kebetulan lambat
end

fprintf('%-10s %8s %8s %9s %10s %12s %9s %9s %9s\n', 'Metode', 'q1', 'q2', 'P[mW]', ...
        'selisih[%]', 'langgar[cm]', 'berhasil', 'waktu[s]', 'evaluasi');
fprintf('%-10s %8.3f %8.3f %9.3f %10s %12s %9s %9s %9s\n', 'analitik', q_opt, P_opt, '-', '-', '-', '-', '-');
for i = 1:nm
    fprintf('%-10s %8.3f %8.3f %9.3f %10.3f %12.4f %6d/%-2d %9.4f %9.0f\n', nama{i}, ringkas(i,:));
end
fprintf('q1, q2, P: run terbaik (P + penalti terkecil). selisih: rata-rata selisih P dari optimum.\n');
fprintf('langgar: pelanggaran kendala terbesar. berhasil: P <= 1%% di atas optimum\n');
fprintf('dan pelanggaran <= 0,1 cm. waktu: median per run. evaluasi: rata-rata per run.\n');

fid = fopen('../hasil/perbandingan.csv', 'w');
fprintf(fid, ['metode,q1_terbaik,q2_terbaik,P_terbaik_mW,selisih_P_rata2_persen,', ...
              'pelanggaran_maks_cm,jumlah_berhasil,jumlah_run,waktu_median_s,evaluasi_rata2\n']);
fprintf(fid, 'analitik,%.5f,%.5f,%.4f,0,0,,,,\n', q_opt, P_opt);
for i = 1:nm
    fprintf(fid, '%s,%.5f,%.5f,%.4f,%.4f,%.5f,%d,%d,%.5f,%.1f\n', nama{i}, ringkas(i,:));
end
fclose(fid);

%% 2. Hasil semua run di sekitar optimum
batas = 85;                             % kurva h3 = 30 memotong sumbu q2 di 81,9 mL/s
[Q1, Q2] = meshgrid(linspace(0, batas, 4*batas + 1));
Qv = [Q1(:), Q2(:)];
Pg = reshape(objektif(Qv), size(Q1));
Cg = kendala(Qv);
C1 = reshape(Cg(:,1), size(Q1));

fig = figure('Name', 'Hasil semua run');
if isprop(fig, 'Theme'), fig.Theme = 'light'; end   % tema terang (R2025a ke atas): garis hitam tetap terlihat
[~, gk] = contour(Q1, Q2, C1, [0 0], 'k', 'LineWidth', 1.5);
hold on;
[~, gp] = contour(Q1, Q2, Pg, 1.01*P_opt*[1 1], '--', 'LineColor', [0.5 0.5 0.5], 'LineWidth', 1.5);
g = [gk, gp, plot(q_opt(1), q_opt(2), 'p', 'MarkerSize', 18, 'MarkerFaceColor', 'y', ...
                  'MarkerEdgeColor', [0.4 0.4 0.4])];
for i = 1:nm                            % penanda run digambar di atas bintang
    H = semua{i};
    g = [g, plot(H(:,1), H(:,2), penanda{i}, 'MarkerSize', 8, 'LineWidth', 1.5)];
end
axis equal; xlim([0 batas]); ylim([0 batas]); grid on;
xlabel('q_1 [mL/s]'); ylabel('q_2 [mL/s]');
legend(g, [{'h_3 = 30 cm (kendala)', 'P = 1,01 x P optimum', 'optimum analitik'}, nama], ...
       'Location', 'northeast');
title('Hasil akhir setiap run');
saveas(gcf, '../hasil/hasil_semua_run.png');

%% 3. Selisih daya setiap run
fig = figure('Name', 'Selisih daya setiap run');
if isprop(fig, 'Theme'), fig.Theme = 'light'; end
hold on; box on;
for i = 1:nm
    n = numel(selisih{i});
    plot(i + linspace(-0.25, 0.25, n), selisih{i}, penanda{i}, 'MarkerSize', 8, 'LineWidth', 1.5);
end
plot([0.5, nm + 0.5], [1, 1], 'k--', 'LineWidth', 1.5);
plot([0.5, nm + 0.5], [0, 0], 'k:');
set(gca, 'XTick', 1:nm, 'XTickLabel', nama);
xlim([0.5, nm + 0.5]); grid on;
ylabel('P di atas optimum analitik [%]');
title('Selisih daya setiap run (garis putus = batas berhasil 1%)');
saveas(gcf, '../hasil/selisih_daya.png');

%% 4. Grafik perbandingan metode
fig = figure('Name', 'Perbandingan metode', 'Position', [100 100 1300 420]);
if isprop(fig, 'Theme'), fig.Theme = 'light'; end
judul  = {'Keberhasilan', 'Waktu komputasi', 'Jumlah evaluasi fungsi'};
sumbuY = {'jumlah run berhasil', 'median waktu per run [ms]', 'evaluasi rata-rata per run'};
kolom  = [6, 8, 9];
skala  = [1, 1000, 1];                  % waktu s -> ms agar label angkanya pendek
for s = 1:3
    subplot(1,3,s);
    nilai = skala(s)*ringkas(:, kolom(s));
    bar(nilai);
    set(gca, 'XTickLabel', nama);
    xtickangle(30);
    ylim([0, 1.15*max(max(nilai), eps)]);
    ylabel(sumbuY{s}); title(judul{s}); grid on;
    label = arrayfun(@(v) sprintf('%.4g', v), nilai, 'UniformOutput', false);
    text((1:nm)', nilai, label, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
end
saveas(gcf, '../hasil/perbandingan_metode.png');

%% 5. Simulasi dinamis dengan debit optimal (tangki mula-mula kosong)
t = (0:1:3600)';                    % langkah 1 s, sama dengan periode sampling paper
h = model_tangki(q_opt, [0, 0, 0], t);
fprintf('Simulasi 3600 s dengan debit optimal: h akhir = [%.2f %.2f %.2f] cm, h tunak = [%.2f %.2f %.2f] cm\n', ...
        h(end,:), h_opt);

fig = figure('Name', 'Simulasi debit optimal');
if isprop(fig, 'Theme'), fig.Theme = 'light'; end
plot(t, h, 'LineWidth', 1.5); hold on;
plot([0, t(end)], [30, 30], 'k--');
xlim([0, t(end)]); grid on;
xlabel('waktu [s]'); ylabel('ketinggian [cm]');
legend('h_1', 'h_2', 'h_3', 'target h_3 = 30 cm', 'Location', 'southeast');
title(sprintf('Tangki kosong diisi dengan q_1 = q_2 = %.2f mL/s', q_opt(1)));
saveas(gcf, '../hasil/simulasi_optimal.png');
fprintf('Tabel dan gambar tersimpan di folder ../hasil\n');
