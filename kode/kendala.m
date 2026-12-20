function [c, ceq] = kendala(q)
%KENDALA Kendala pertidaksamaan c <= 0 [cm], dalam format nonlcon fmincon.
%   c(:,1) = 30 - h3 : tangki 3 minimal 30 cm (target, sama dengan y0 paper)
%   c(:,2) = h1 - 62 : tangki 1 tidak meluap (tinggi maksimum 0,62 m, Tabel I)
%   Saat tunak h1 selalu paling tinggi, jadi cukup h1 yang dicek meluap.
%   q = [q1 q2] [mL/s], boleh beberapa baris (satu baris kendala per q).

h   = tinggi_tunak(q);
c   = [30 - h(:,3), h(:,1) - 62];
ceq = [];
end
