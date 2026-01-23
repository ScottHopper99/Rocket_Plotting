function [g,funcname,pltname0] = g_def(BGFT,V,P,x,y,z,t)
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
    
    %Import Parameters
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q; b = P.b;
    
    %Background State Functions
    [U0,B0,rho0,T0] = BG(P,BGFT,x,y,z,t);
    
    %% Defining Function:

    Quantity = 'ps';    %Quantity to be plotted (change manually). [Options: 'du' -- ux perturbation, 'da' -- Bx perturbation, 'dr' -- rho perturbation, 'dt' -- T perturbation, 'ps' -- Power spectrum, 'sa' -- Specific angular momentum, 'cu' -- Custom quantity (manually defined)]
    
    %Define Function g:
    switch Quantity
        case 'du'
            g = ux - U0;
            funcname = '\delta u_x';
            pltname0 = 'uxPert';
        case 'da'
            g = Bx - B0;
            funcname = '\delta B_x';
            pltname0 = 'BxPert';
        case 'dr'
            g = rho - rho0;
            funcname = '\delta \rho';
            pltname0 = 'rhoPert';
        case 'dt'
            g = T - T0;
            funcname = '\delta T';
            pltname0 = 'TPert';
        case 'ps'   %Power spectrum (only use when using K and L coordinates)
            PS = zeros(length(x),length(y),length(z));

            for i = 1:length(z)
                f_xy = squeeze(uz(:,:,i));
                 PS(:,:,i) = (abs(fftshift(fft2(f_xy))).^2);  %Power spectrum
            end
            g = PS;
            funcname = '|\bar{u_{z}}|^{2}';
            pltname0 = 'PowerSpec';
        case 'sa' %Specific angular momentum
            %Any other function. (Manually defined here).    
            nx = length(x); ny = length(y); nz = length(z);
            L = zeros(nx,ny,nz);
            for i = 1:nx
                for j = 1:ny
                    for k = 1:nz
                        lx = y(j)*uz(i,j,k) - z(k)*uy(i,j,k);
                        ly = z(k)*ux(i,j,k) - x(j)*uz(i,j,k);
                        lz = x(i)*uy(i,j,k) - y(j)*ux(i,j,k);
                        L(i,j,k) = sqrt(lx^2 + ly^2 + lz^2);
                    end
                end
            end
            g = L; %Specific angular momentum
            funcname = '\ell';
            pltname0 = 'SAM';            
        case 'cu'
            %Any other function. (Manually defined here).    
            g = Par_x(By,x,y,z) - Par_y(Bx,x,y,z);  %Vertical current
            funcname = '\j_z';
            pltname0 = 'Curr_z';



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