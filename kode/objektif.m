function P = objektif(q)
%OBJEKTIF Daya hidrolik total kedua pompa saat tunak [mW].
%   P = OBJEKTIF(q), q = [q1 q2] [mL/s], boleh beberapa baris.
%   Pompa i mendorong air ke dasar tangki i, melawan kolom air setinggi h_i,
%   sehingga P = rho*g*(q1*h1 + q2*h2). Gesekan pipa diabaikan.

rho = 1000;                                 % massa jenis air [kg/m^3]
g   = 9.81;                                 % gravitasi [m/s^2]

q_si = q*1e-6;                              % mL/s -> m^3/s
h_si = tinggi_tunak(q)/100;                 % cm -> m
P = 1000*rho*g*(q_si(:,1).*h_si(:,1) + q_si(:,2).*h_si(:,2));   % W -> mW
end
