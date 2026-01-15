function [U0,B0,rho0,T0] = BG(P,x,y,z)
    %Here we define background quantities for use in custom functions like
    %g_def and TSfunc.
    nz = length(z);
    ny = length(y);
    nx = length(x);
    [X,Y,Z] = meshgrid(y,x,z);  %Meshgrid for use in background quantities

    %Import Parameters:
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q;

    
    %Background Flow:   
    f = @(zz) (S/5).*tanh(5.*(zz - 0.5));

    U0 = f(Z);
    
    dz = 1/(nz - 1);

    a0 = (18*f(dz) - 9*f(2*dz) + 2*f(3*dz))/11;
    a1 = (18*f(1-dz) - 9*f(1-2*dz) + 2*f(1-3*dz))/11;

    U0(:,:,1) = a0;
    U0(:,:,nz) = a1;
    
    %Background Field:
    B0 = 1;
    
    %Background Density:
    rho0 = (1 + theta*Z).^m;
    
    %Background Temperature:
    T0 = 1 + theta*Z;
end