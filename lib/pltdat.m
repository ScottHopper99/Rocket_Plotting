%% Plotting Data Handling
function pdat = pltdat(BGFT,i,DataDirectory,Pars,Plt_quantity,H_coor,V_coor,F_coor_Ind,x,y,z)
    if  i < 10
        Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
    elseif i < 100
        Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
    else
        Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
    end
    
   
    kappa = Pars(1);
    F = Pars(2);
    m = Pars(3);
    gamma = Pars(4);
    Pr = Pars(5);
    zeta = Pars(6);
    Ta0 = Pars(7);
    theta = Pars(8);
    phi = Pars(9);
    S = Pars(10);
    Ra = Pars(11);
    Q = Pars(12);
    b = Pars(13);

    %Import Variables:
    Bx = ncread(Dat,'Bx'); %x field
    By = ncread(Dat,'By'); %y field
    Bz = ncread(Dat,'Bz'); %z field
    ux = ncread(Dat,'U'); %x flow
    uy = ncread(Dat,'V'); %y flow
    uz = ncread(Dat,'W'); %z flow
    T = ncread(Dat,'T'); %Temperature
    rho = ncread(Dat,'R'); %Density

    switch Plt_quantity
        case 'u'
            func = ux;
            funcname = 'u_x';
            pltname0 = 'ux';
        case 'v'
            func = uy;
            funcname = 'u_y';
            pltname0 = 'uy';
        case 'w'
            func = uz;
            funcname = 'u_z';
            pltname0 = 'uz';
        case 'a'
            func = Bx;
            funcname = 'B_x';
            pltname0 = 'Bx';
        case 'b'
            func = By;
            funcname = 'B_y';
            pltname0 = 'By';
        case 'c'
            func = Bz;
            funcname = 'B_z';
            pltname0 = 'Bz';

        case 'r'
            func = rho;
            funcname = '\rho';
            pltname0 = 'rho';
        case 't'
            func = T;
            funcname = 'T';
            pltname0 = 'T';
        case 'g'
            %Custom function to be defined manually in 'g_def.m' file!
            Variables = struct('ux', ux, 'uy', uy, 'uz', uz, 'Bx', Bx, 'By', By, 'Bz', Bz, 'rho', rho, 'T', T);
            Parameters = struct('kappa',kappa,'F',F,'m',m,'gamma',gamma,'Pr',Pr,'zeta',zeta,'Ta0',Ta0,'theta',theta,'phi',phi,'S',S,'Ra',Ra,'Q',Q,'b',b);
            [func,funcname,pltname0] = g_def(BGFT,Variables,Parameters,x,y,z,ncread(Dat,'time'));
    end
    
    if strcmp(H_coor,'K') && strcmp(V_coor,'L')
        %Working in Fourier space
        Fixed_coor = 'z';
        dx = (x(2) - x(1));
        dy = (y(2) - y(1));
        Hdat = ([-length(x)/2:-1,0:length(x)/2-1]).*(2*pi/(max(x) + dx));
        Vdat = ([-length(y)/2:-1,0:length(y)/2-1]).*(2*pi/(max(y) + dy));
       
        Fixed_coor_val = z(F_coor_Ind);
        f = squeeze(func(:,:,F_coor_Ind))';
    
        pltname = char(pltname0 + "_" + 'k_x' + 'k_y');
        ttle = sprintf('$%s(%s,%s)$ at $%s = %.3f$, $t = %.3f$', ...
        funcname, 'k_x', 'k_y', Fixed_coor, Fixed_coor_val, ncread(Dat,'time'));
        xlab = '$k_x$';
        ylab = '$k_y$';
    else    
    
        if strcmp(H_coor,'x') && strcmp(V_coor,'y')
            Fixed_coor = 'z';
            Hdat = x;
            Vdat = y;
            Fixed_coor_val = z(F_coor_Ind);
            f = squeeze(func(:,:,F_coor_Ind))';
        elseif strcmp(H_coor,'x') && strcmp(V_coor,'z')
            Fixed_coor = 'y';
            Hdat = x;
            Vdat = z;
            Fixed_coor_val = y(F_coor_Ind);
            f = squeeze(func(:,F_coor_Ind,:))';
        elseif strcmp(H_coor,'y') && strcmp(V_coor,'z')
            Fixed_coor = 'x';
            Hdat = y;
            Vdat = z;
            Fixed_coor_val = x(F_coor_Ind);
            f = squeeze(func(F_coor_Ind,:,:))';        
        end
        pltname = char(pltname0 + "_" + H_coor + V_coor);   
    
        ttle = sprintf('$%s(%s,%s)$ at $%s = %.3f$, $t = %.3f$', ...
        funcname, H_coor, V_coor, Fixed_coor, Fixed_coor_val, ncread(Dat,'time'));
        xlab = sprintf('$ %s $',H_coor);
        ylab = sprintf('$ %s $',V_coor);
    end
    

    
    pdat.f = f;
    pdat.Hdat = Hdat;
    pdat.Vdat = Vdat;
    pdat.xlab = xlab;
    pdat.ylab = ylab;
    pdat.ttle = ttle;
    pdat.pltname = pltname;
end