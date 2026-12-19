function h = tinggi_tunak(q)
%TINGGI_TUNAK Ketinggian air ketiga tangki saat tunak [cm].
%   h = TINGGI_TUNAK(q), q = [q1 q2] debit pompa [mL/s]. q boleh beberapa
%   baris (satu baris = satu calon solusi); h = [h1 h2 h3] untuk tiap baris.
%   Saat tunak dh/dt = 0 pada Pers. (6a)-(6c) paper, sehingga q13 = q32 = q1
%   dan q20 = q1 + q2. Pers. (4)-(5) dibalik: beda tinggi = (q/(mu*Phi))^2/(2g).

mu13 = 0.5;  mu32 = 0.5;  mu20 = 0.675;    % koefisien aliran, Tabel I paper
Phi  = 5e-5;                                % luas penampang pipa [m^2], Tabel I
g    = 9.81;                                % gravitasi [m/s^2]

q1 = q(:,1)*1e-6;                           % mL/s -> m^3/s
q2 = q(:,2)*1e-6;
h2 = ((q1 + q2)/(mu20*Phi)).^2/(2*g);       % keluaran tangki 2: q20 = q1 + q2
h3 = h2 + (q1/(mu32*Phi)).^2/(2*g);         % tangki 3 -> 2: q32 = q1
h1 = h3 + (q1/(mu13*Phi)).^2/(2*g);         % tangki 1 -> 3: q13 = q1
h  = 100*[h1, h2, h3];                      % m -> cm
end
