function [xbest, Jbest, info] = ga_manual(fun, lb, ub, opsi)
%GA_MANUAL Genetic Algorithm kode biner, mengikuti 8 langkah Rao (Subbab 13.2.5).
%   [xbest, Jbest, info] = GA_MANUAL(fun, lb, ub, opsi) meminimumkan J = fun(X)
%   dengan lb <= x <= ub. fun menerima satu populasi sekaligus (satu baris =
%   satu individu) dan mengembalikan vektor kolom J.
%   Field opsi (semua opsional, nilai bawaan di kurung): nbit bit per variabel
%   (10), m ukuran populasi (50), pc peluang crossover (0.9), pm peluang
%   mutasi per bit (0.01), imax generasi maksimum (100), sfmax batas simpangan
%   baku fitness untuk berhenti (0), elit simpan individu terbaik (true),
%   gray pakai kode Gray (false).
%   Elitisme dan kode Gray adalah tambahan di luar buku Rao.

% Langkah 1: parameter dan panjang string
if nargin < 4, opsi = struct(); end
nbit  = ambil(opsi, 'nbit',  10);
m     = ambil(opsi, 'm',     50);
pc    = ambil(opsi, 'pc',    0.9);
pm    = ambil(opsi, 'pm',    0.01);
imax  = ambil(opsi, 'imax',  100);
sfmax = ambil(opsi, 'sfmax', 0);
elit  = ambil(opsi, 'elit',  true);
gray  = ambil(opsi, 'gray',  false);

lb = lb(:)';  ub = ub(:)';
l  = numel(lb)*nbit;

% Langkah 2: populasi awal acak dan fitness F = 1/(1+J), Pers. (13.5)
pop = rand(m, l) < 0.5;
X   = dekode(pop, lb, ub, nbit, gray);
J   = fun(X);
F   = 1 ./ (1 + J);
nfe = m;

[Jbest, ib] = min(J);
xbest = X(ib,:);
sbest = pop(ib,:);

riwayat_terbaik = zeros(imax, 1);
riwayat_rata2   = zeros(imax, 1);
riwayat_sf      = zeros(imax, 1);
alasan = sprintf('mencapai generasi maksimum (%d)', imax);

for i = 1:imax
    % Langkah 3: reproduksi dengan roulette wheel, Pers. (13.11)
    kumulatif = cumsum(F / sum(F));
    kumulatif(end) = 1;
    pool = false(m, l);
    for k = 1:m
        pool(k,:) = pop(find(kumulatif >= rand, 1, 'first'), :);
    end

    % Langkah 4: crossover satu titik dengan peluang pc
    anak = pool;
    for k = 1:2:m-1
        if rand < pc
            titik = randi(l-1);
            anak(k,   titik+1:end) = pool(k+1, titik+1:end);
            anak(k+1, titik+1:end) = pool(k,   titik+1:end);
        end
    end

    % Langkah 5: mutasi bit demi bit dengan peluang pm
    anak = xor(anak, rand(m, l) < pm);

    if elit
        anak(randi(m), :) = sbest;
    end
    pop = anak;

    % Langkah 6: fitness populasi baru dan simpangan bakunya
    X   = dekode(pop, lb, ub, nbit, gray);
    J   = fun(X);
    F   = 1 ./ (1 + J);
    sf  = std(F);
    nfe = nfe + m;

    [Jmin, ib] = min(J);
    if Jmin < Jbest
        Jbest = Jmin;
        xbest = X(ib,:);
        sbest = pop(ib,:);
    end
    riwayat_terbaik(i) = Jbest;
    riwayat_rata2(i)   = mean(J);
    riwayat_sf(i)      = sf;

    % Langkah 7: uji konvergensi
    if sf <= sfmax
        alasan = sprintf('simpangan baku fitness <= %g pada generasi %d', sfmax, i);
        break;
    end
    % Langkah 8: uji jumlah generasi (oleh perulangan for)
end

info.generasi        = i;
info.nfe             = nfe;
info.riwayat_terbaik = riwayat_terbaik(1:i);
info.riwayat_rata2   = riwayat_rata2(1:i);
info.riwayat_sf      = riwayat_sf(1:i);
info.alasan          = alasan;
end


function X = dekode(pop, lb, ub, nbit, gray)
% Pers. (13.2): x = x_l + (x_u - x_l)/(2^nbit - 1) * nilai desimal string
bobot = 2.^(nbit-1:-1:0)';
X = zeros(size(pop, 1), numel(lb));
for j = 1:numel(lb)
    bit = double(pop(:, (j-1)*nbit+1 : j*nbit));
    if gray
        bit = mod(cumsum(bit, 2), 2);   % kode Gray -> biner
    end
    X(:, j) = lb(j) + (ub(j) - lb(j)) * (bit*bobot) / (2^nbit - 1);
end
end


function v = ambil(s, nama, bawaan)
if isfield(s, nama)
    v = s.(nama);
else
    v = bawaan;
end
end
