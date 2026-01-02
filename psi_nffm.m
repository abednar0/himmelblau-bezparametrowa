function val = psi_nffm(x, xk, fk, f, lb, ub, params)
% Parameter-free filled function (NFFM)

fx = f(x);
t = fx - fk;

if t >= 0
    phi = 0;
else
    phi = (t^2);
end

r2 = sum((x - xk).^2);
psi = -atan(r2) * (1 + phi);

val = psi + boundary_penalty(x, lb, ub, params.boundPenalty);
end
