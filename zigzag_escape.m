function Xi_new = zigzag_escape(Xi, BestX, beta1, theta_max_deg)
% Xi: current position of the i-th kangaroo (1 x D)
% Xselected: Random Selected best position (1 x D)
% beta1: scaling factor (0 < beta <= 1)
% theta_max_deg: maximum angular turn in degrees (e.g., 30°)
% Xi_new: updated position after zig-zag behavior

D = length(Xi);                     % Number of dimensions
theta_max = deg2rad(theta_max_deg);% Convert angle to radians
r = rand;                           % Random number in [0,1]
theta = theta_max * (2*r - 1);     

% Compute the direction vector from Xi to Xselected
V = BestX-Xi;                    % Current vector

% Normalize to unit vector to define direction
V_unit = V / norm(V + eps);        % Avoid division by zero

% Generate a perpendicular direction (for rotation) using Gram-Schmidt
if D >= 2
    % Generate a random vector that is not parallel to V_unit
    rand_vec = rand(1, D);
    rand_vec = rand_vec - dot(rand_vec, V_unit) * V_unit; % Orthogonalize
    U = rand_vec / norm(rand_vec + eps);                  % Normalize
else
    % For 1D, zig-zag becomes simple sign flip
    U = 1;
end

% Apply angular perturbation (rotate in the V-U plane)
V_rot = cos(theta)*V + sin(theta)*U*norm(V);  % Angular rotation

% Update position with Zig-Zag Escape
dim=length(Xi);

Xi_new = Xi +  beta1 * sign(theta) *randn(1,dim).* V_rot;



end
