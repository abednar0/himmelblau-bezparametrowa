function dirs = build_directions(n)
% build_directions  Deterministyczny zestaw kierunków (kolumny).
% W 2D: ZAWSZE 8 kierunków = 4 osie + 4 ukośne.
% W n>2: osie ±e_i + ograniczona liczba "ukośnych" par ±(e_i ± e_j).

if n == 2
    % Zamiast sztywnych 8, generujemy np. 32 kierunki (co ~11 stopni)
    % To znacznie zwiększa szansę trafienia w "rynne" funkcji wypełniającej.
    num_angles = 32; 
    theta = linspace(0, 2*pi, num_angles+1); 
    theta(end) = []; % usuwamy powtórzenie 2*pi (to samo co 0)
    
    dirs = [cos(theta); sin(theta)];
    return;
end

% n-D: osie
dirs = [eye(n), -eye(n)];

% Dodajemy kilka ukośnych par (e_i ± e_j), ale z limitem liczby
extra = [];
maxExtraCols = 6*n;

for i = 1:n
    for j = (i+1):n
        v1 = zeros(n,1); v1(i)=1; v1(j)= 1;
        v2 = zeros(n,1); v2(i)=1; v2(j)=-1;

        extra = [extra, v1, -v1, v2, -v2]; %#ok<AGROW>

        if size(extra,2) >= maxExtraCols
            break;
        end
    end
    if size(extra,2) >= maxExtraCols
        break;
    end
end

dirs = [dirs, extra];
dirs = dirs ./ vecnorm(dirs);

end
