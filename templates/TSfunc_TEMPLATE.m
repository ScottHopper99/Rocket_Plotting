function [g,t,Intx,Inty,Intz,plt_name,plt_label] = TSfunc(ind,SnapsVec,DataDirectory,P,x,y,z)
    %THIS IS THE FUNCTION WHICH WE PRODUCE A TIME SERIES FROM. IT IS A 3D
    %FUNCTION DEFINED AT EACH SNAPSHOT, AND INTEGRALS IN THE MAIN TIME
    %STEPPING SEQUENCE WILL TAKE CARE OF THE SPATIAL DEPENDENCE AS
    %SPECIFIED BY THE CORRECT CHOICES OF INTEGRAL FLAGS.
    
    import Calc.* %Import calculus package
    
    i = SnapsVec(ind);
    if i < 10
        Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
    elseif i < 100
        Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
    else
        Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
    end 

    %Import Parameters
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q;
    
    %Background State Functions
    [U0,B0,rho0,T0] = BG(P,x,y,z);
    
    %Import Variables:
    Bx = ncread(Dat,'Bx'); %x field
    By = ncread(Dat,'By'); %y field
    Bz = ncread(Dat,'Bz'); %z field
    ux = ncread(Dat,'U'); %x flow
    uy = ncread(Dat,'V'); %y flow
    uz = ncread(Dat,'W'); %z flow
    T = ncread(Dat,'T'); %Temperature
    rho = ncread(Dat,'R'); %Density

    t = ncread(Dat,'time'); %Time of snapshot
    
    dx = x(2) - x(1);
    dy = y(2) - y(1);
    Lx = max(x)+dx;    %Length of x domain
    Ly = max(y)+dy;    %Length of y domain
    Lz = max(z);    %Length of x domain



    %Define Time Series Quantity Here:
    %g = sqrt(Ta0)*kappa*Pr.*U0.*(uz.*cos(phi) - uy.*sin(phi)); %Coriolis contribution
    
    %g = rho.*(sqrt(Ta0)*kappa*Pr.*U0.*(uz.*cos(phi) - uy.*sin(phi)) - kappa*Pr.*ux.*Par_zz(ux,x,y,z)./rho0); %rho(u.f)

    g = sqrt(F).*By;


    %Define Which Integrals to Perform: [Set to 0 or 1. At least two of
    %these flags must be on (1)]
    Intx = 1;
    Inty = 1;
    Intz = 0;

    %Define Name and Title of Plot:
    plt_name = 'Av_By_z_t'; %Used for naming figure file
    plt_label = '$\sqrt{F} \langle B_{y} \rangle (z,t)$';   %Used for labelling/ titling plot


end