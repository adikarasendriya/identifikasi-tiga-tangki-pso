function h = model_tangki(q, h0, t)
%MODEL_TANGKI Simulasi ketinggian air tiga tangki, Pers. (4)-(6c) paper.
%   h = MODEL_TANGKI(q, h0, t)
%   q  : debit pompa konstan [q1 q2] [mL/s]
%   h0 : ketinggian awal [h1 h2 h3] [cm]
%   t  : vektor waktu dengan langkah tetap [s]
%   h  : ketinggian [h1 h2 h3] di setiap waktu, N x 3 [cm]
%   Integrasi Euler: h(k+1) = h(k) + dt * dh/dt.

A    = 0.0154;                              % luas penampang tangki [m^2], Tabel I paper
Phi  = 5e-5;                                % luas penampang pipa [m^2], Tabel I
mu13 = 0.5;  mu32 = 0.5;  mu20 = 0.675;    % koefisien aliran, Tabel I
hmax = 0.62;                                % tinggi maksimum air [m], Tabel I
g    = 9.81;                                % gravitasi [m/s^2]

dt = t(2) - t(1);
q1 = q(1)*1e-6;                             % mL/s -> m^3/s
q2 = q(2)*1e-6;
N  = numel(t);
h  = zeros(N, 3);
h(1,:) = h0/100;                            % cm -> m
for k = 1:N-1
    h1 = h(k,1);  h2 = h(k,2);  h3 = h(k,3);
    q13 = mu13*Phi*sign(h1-h3)*sqrt(2*g*abs(h1-h3));   % Pers. (4)
    q32 = mu32*Phi*sign(h3-h2)*sqrt(2*g*abs(h3-h2));   % Pers. (4)
    q20 = mu20*Phi*sqrt(2*g*h2);                        % Pers. (5)
    dh  = [q1 - q13, q2 + q32 - q20, q13 - q32]/A;      % Pers. (6a)-(6c)
    h(k+1,:) = min(max(h(k,:) + dt*dh, 0), hmax);      % tidak < 0, meluap di hmax
end
h = 100*h;                                  % m -> cm
end
