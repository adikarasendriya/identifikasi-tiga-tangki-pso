%JALANKAN_SEMUA Menjalankan semua tahap berurutan (untuk video demo).
%   Jalankan dari folder kode/. Keluaran Command Window juga disimpan ke
%   ../hasil/log_jalankan_semua.txt.

clc;
diary off;                          % tutup log lama jika run sebelumnya terhenti
set(groot, 'DefaultFigureWindowStyle', 'normal');   % gambar tidak di-dock (R2025a ke atas)
if ~isfolder('../hasil'), mkdir('../hasil'); end
if isfile('../hasil/log_jalankan_semua.txt'), delete('../hasil/log_jalankan_semua.txt'); end
diary('../hasil/log_jalankan_semua.txt');

fprintf('===== 1. Solusi analitik dan grafis =====\n');
solusi_analitik;
fprintf('\n===== 2. fmincon =====\n');
main_fmincon;
fprintf('\n===== 3. Genetic Algorithm =====\n');
main_ga;
fprintf('\n===== 4. Perbandingan =====\n');
bandingkan;

diary off;

% Buang tag hyperlink <a href=...> dari pesan fmincon yang ikut terekam diary
berkas = '../hasil/log_jalankan_semua.txt';
teks   = regexprep(fileread(berkas), '<a\s[^>]*>|</a>', '');
fid = fopen(berkas, 'w'); fprintf(fid, '%s', teks); fclose(fid);
