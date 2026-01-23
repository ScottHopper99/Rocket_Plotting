function [U0,B0,rho0,T0] = BG(P,BGFT,x,y,z,t)
    %Here we define background quantities for use in custom functions like
    %g_def and TSfunc.
    nz = length(z);
    ny = length(y);
    nx = length(x);
    [X,Y,Z] = meshgrid(y,x,z);  %Meshgrid for use in background quantities

    %Import Parameters:
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q; b = P.b;

    
    %Background Flow:   
    f = @(zz) (S/b).*tanh(b.*(zz - 0.5));

    U0 = f(Z);
    
    dz = 1/(nz - 1);

    a0 = (18*f(dz) - 9*f(2*dz) + 2*f(3*dz))/11;
    a1 = (18*f(1-dz) - 9*f(1-2*dz) + 2*f(1-3*dz))/11;

    U0(:,:,1) = a0;
    U0(:,:,nz) = a1;
    
    %Background Field (Horizontal):
    switch BGFT
        case 'U'
            %Uniform field (can also be vertical if no horizontal field or
            %shear is included)
            B0 = 1; 
        case 'S'
            %Constant sech^2 field of order unity (assumes the same scaling as shear (i.e.
            %b))
            B0 = sech(b.*(zz - 0.5)).^2;
            
            %Can often be accompanied by a background (uniform) vertical
            %field, but this will have to be accounted for manually when
            %performing calculations that call on the background state.
        case 'St'
            %Wound-up sech^2 field
            B0 = S*(sech(b.*(zz - 0.5)).^2).*t;
            
            %Typically also requires an assumption that Bz has a background
            %state of 1. This will need to be applied to any calculations
            %manually however, as the background field here is assumed to
            %just be a horizontal field (except in the U case, where it
            %could just as easily be a vertical field in the regime where
            %there is no horizontal field and only a vertical field with no shear to stretch it out).
        case 'C'
            %Custom (manually defined here)
            B0 = 0;
    end
    
    %Background Density:
    rho0 = (1 + theta*Z).^m;
    
    %Background Temperature:
    T0 = 1 + theta*Z;
end