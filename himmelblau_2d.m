function y = himmelblau_2d(x)
% Funkcja Himmelblau (tylko 2D).
% Posiada 4 identyczne minima globalne o wartości f(x) = 0:
% 1. (3.0, 2.0)
% 2. (-2.805118, 3.131312)
% 3. (-3.779310, -3.283186)
% 4. (3.584428, -1.848126)
%
% Typowy zakres: [-6, 6].

x1 = x(1);
x2 = x(2);

term1 = (x1^2 + x2 - 11)^2;
term2 = (x1 + x2^2 - 7)^2;

y = term1 + term2;
end