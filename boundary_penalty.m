function pen = boundary_penalty(x, lb, ub, w)
% Soft quadratic penalty for box constraints

d = zeros(size(x));
d(x < lb) = lb(x < lb) - x(x < lb);
d(x > ub) = x(x > ub) - ub(x > ub);

pen = w * sum(d.^2);
end
