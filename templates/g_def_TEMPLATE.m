function [g,funcname,pltname0] = g_def(BGFT,V,P,Av_Flag,x,y,z,t)
    %Custom function g definition. Here we define the function itself (func),
    %the name of the function (funcname), and the handle for the plot name
    %(pltname0).
    
    import Calc.* %Import calculus package

    %% Importing & Defining Useful Quantities:
    
    %Import Variables
    ux = V.ux; uy = V.uy; uz = V.uz; 
    Bx = V.Bx; By = V.By; Bz = V.Bz;
    rho = V.rho; T = V.T;

    [X,Y,Z] = meshgrid(y,x,z);

    nx = length(x);
    ny = length(y);
    nz = length(z);
    dx = x(2) - x(1);
    dy = y(2) - y(1);
    Lx = max(x) + dx;
    Ly = max(y) + dy;
    Lz = max(z);
    
    %Import Parameters
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q; b = P.b;
    
    %Background State Functions
    [U0,A0,C0,rho0,T0] = BG(P,BGFT,x,y,z,t,V);
    
    %% Defining Function:

    
    %Define Function g:
    g = rho.*T;
    funcname = 'P';
    pltname0 = 'Pressure';
              

    end
   
    
    %g is the actual function g (which is a 3D array) defined manually in
    %terms of the other quantities defined above. E.g. ux - U0 will give
    %the perturbation to u_x.
    
    %funcname is the name of the function itself and is used in the title of the
    %plot. E.g. \delta u_x will lead to a plot with the title $\delta u_x$
    %(which refers to the perturbation to u_x in mathematical [Latex]
    %notation).
    
    %pltname0 is the name of the function which preceeds the variables in the
    %filename of the plot. E.g. uxPert_xz is a plot of the perturbation to u_x(x,z) and so the corresponding
    %pltname0 would be uxPert (with_xz added in later).
end