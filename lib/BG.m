function [U0,B0,A0,rho0,T0] = BG(P,BGFT,x,y,z,t,V)
    %Here we define background quantities for use in custom functions like
    %g_def and TSfunc.

    import Calc.* %Import calculus package

    %Import Variables
    if isstruct(V)
        ux = V.ux; uy = V.uy; uz = V.uz; 
        Bx = V.Bx; By = V.By; Bz = V.Bz;
        rho = V.rho; T = V.T;
    elseif isstring(V)
        Dat = V;
        Bx = ncread(Dat,'Bx'); %x field
        By = ncread(Dat,'By'); %y field
        Bz = ncread(Dat,'Bz'); %z field
        ux = ncread(Dat,'U'); %x flow
        uy = ncread(Dat,'V'); %y flow
        uz = ncread(Dat,'W'); %z flow
        T = ncread(Dat,'T'); %Temperature
        rho = ncread(Dat,'R'); %Density
    end

    nz = length(z);
    ny = length(y);
    nx = length(x);
    dx = x(2) - x(1);
    dy = y(2) - y(1);
    Lx = max(x) + dx;
    Ly = max(y) + dy;
    Lz = max(z);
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
    
    %Background Field (Horizontal [B0] and Vertical [A0]):
    switch BGFT
        case 'Av'
            %Calculates A0 and B0 by taking the xy average of Bx at a given time
            B0 = DimCon1_3(Avxy(Bx,x,y,z),nx,ny,nz,'z');
            A0 = DimCon1_3(Avxy(Bz,x,y,z),nx,ny,nz,'z');
            %Works because Bx = B0 + bx, and bx looks like
            %\hat{b}_{x}(z)exp[i(k_x x + k_y y)]exp(\sigma t) (in the
            %linear phase at least), and so averaging over x and y leads to
            %the perturbation term going to zero, while the background
            %state remains unaffected (since it is independent of x and y).

        case 'U'
            %Uniform field (can also be vertical if no horizontal field or
            %shear is included)
            B0 = 1; 
            A0 = 0; %We are unlikely to have any vertical field present in this case.
        case 'S'
            %Constant sech^2 field of order unity (assumes the same scaling as shear (i.e.
            %b))
            B0 = sech(b.*(Z - 0.5)).^2;
            A0 = DimCon1_3(Avxy(Bz,x,y,z),nx,ny,nz,'z'); %Could be either 0 or 1 so to avoid the uncertainty, we will find A0 from the average of Bz here.
        case 'St'
            %Wound-up sech^2 field
            B0 = S*(sech(b.*(Z - 0.5)).^2).*t;
            A0 = 1; %Usually accompanied by a uniform vertical field of order unity
        case 'C'
            %Custom (manually defined here)
            B0 = 0;
            A0 = 0;
    end
    
    %Background Density:
    rho0 = (1 + theta*Z).^m;
    
    %Background Temperature:
    T0 = 1 + theta*Z;
end