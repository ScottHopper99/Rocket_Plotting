%% Plotting Data Handling
function pdat = pltdat(BGFT,i,DataDirectory,Pars,Plt_quantity,H_coor,V_coor,F_coor_Ind,AvFlag,x,y,z,ISFlag,WNUnitMode,Norm_Flag)
    
    import Calc.*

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


    nx = length(x);
    ny = length(y);
    nz = length(z);
    dx = x(2) - x(1);
    dy = y(2) - y(1);
    Lx = max(x) + dx;
    Ly = max(y) + dy;
    Lz = max(z);

    Variables = struct('ux', ux, 'uy', uy, 'uz', uz, 'Bx', Bx, 'By', By, 'Bz', Bz, 'rho', rho, 'T', T);
    Parameters = struct('kappa',kappa,'F',F,'m',m,'gamma',gamma,'Pr',Pr,'zeta',zeta,'Ta0',Ta0,'theta',theta,'phi',phi,'S',S,'Ra',Ra,'Q',Q,'b',b);

    %Background State
    [U0,A0,C0,rho0,T0] = BG(Parameters,BGFT,x,y,z,ncread(Dat,'time'),Variables);
    
    
    PSFlag = 0; %Power spectrum flag (used to distinguish if power spectrum is being used as it is a special case in this code).

    if ISFlag > 0
        %Cannot use coordinate averaging for isosurface plots.
        AvFlag = 0;
    end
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
        case 'du'
            func = ux - U0;
            funcname = '\delta\!u_x';
            pltname0 = 'uxPert';
        case 'da'
            func = Bx - A0;
            funcname = '\delta\!B_x';
            pltname0 = 'BxPert';
        case 'dc'
            func = Bz - C0;
            funcname = '\delta\!B_z';
            pltname0 = 'BzPert';
        case 'dr'
            func = rho - rho0;
            funcname = '\delta\!\rho';
            pltname0 = 'rhoPert';
        case 'dt'
            func = T - T0;
            funcname = '\delta\!T';
            pltname0 = 'TPert';
        case 'ps'
            PSFlag = 1;
            if ISFlag > 0
                %Cannot use ISFlag > 0 when using ps
                ISFlag = 0;
            end
            PS = zeros(length(x),length(y),length(z));
            if AvFlag == 1 %Averaging for power spectrum is actually carried out here (unlike everything else)
                f_xy = zeros(nx,ny);
                for ix = 1:nx
                    for iy = 1:ny
                        f_xy(ix,iy) = ZInt(squeeze(uz(ix,iy,:)),z);
                    end
                end
            elseif AvFlag == 0 %Original (un-avergaed) power spectrum

            else
                disp('Incorrect value specified for AvFlag. Must be either 1 or 0.')
                disp('Defaulting to 0.')
                AvFlag = 0;
            end

            for i = 1:nz
                if AvFlag == 0
                    f_xy = squeeze(uz(:,:,i));
                end
                PS(:,:,i) = (abs(fftshift(fft2(f_xy(:,:)))).^2);  %Power spectrum
            end
            func = PS;
            

            if AvFlag == 1
                funcname = '|\mathcal{F}\left[\langle u_{z} \rangle_{z}\right]|^{2}';
                pltname0 = 'Avz_PowerSpec';
            else
                funcname = '|\mathcal{F}\left[u_{z}\right]|^{2}';
                pltname0 = 'PowerSpec';
            end

            %Automatically set the horizontal and vertical coordinates to
            %be kx and ky
            H_coor = 'K'; V_coor = 'L';

        case 'g'
            %Custom function to be defined manually in 'g_def.m' file!
            Variables = struct('ux', ux, 'uy', uy, 'uz', uz, 'Bx', Bx, 'By', By, 'Bz', Bz, 'rho', rho, 'T', T);
            Parameters = struct('kappa',kappa,'F',F,'m',m,'gamma',gamma,'Pr',Pr,'zeta',zeta,'Ta0',Ta0,'theta',theta,'phi',phi,'S',S,'Ra',Ra,'Q',Q,'b',b);
            [func,funcname,pltname0] = g_def(BGFT,Variables,Parameters,AvFlag,x,y,z,ncread(Dat,'time'));
    end
    
    AbFlag = 0; %Abort flag (used to skip code that would rely on an output from this function when one cannot be provided due to an error).
       
    if strcmp(H_coor,'K') && strcmp(V_coor,'L')
        %Working in Fourier space
        %This should usually mean that we are working with the power
        %spectrum, and hence the averaging protocol is taken care of in
        %g_def instead of here.
        Fixed_coor = 'z';

        %Determine fixed coordinate value
        FCVec = z;
        if ischar(F_coor_Ind)
            if strcmp(F_coor_Ind,'mp')
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            elseif strcmp(F_coor_Ind,'end')
                %Use length of array to get the value at the end of the
                %array
                FCInd = length(FCVec);
            else 
                %Incorrect value entered, but just resorts to using mp by
                %default in this case.
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            end
        elseif isinteger(F_coor_Ind) == true
            %An integer for the index has been entered so use that
            FCInd = F_coor_Ind;
        elseif ischar(F_coor_Ind) == false && isinteger(F_coor_Ind) == false && isreal(F_coor_Ind) == true
            %Find the index of the number in the array that is closest to
            %the desired value
            diff = abs(F_coor_Ind - FCVec); %Find differences between the desired value and each value in the array
            [~,FCInd] = min(diff);
        end

        

        dx = (x(2) - x(1));
        dy = (y(2) - y(1));
        Hdat = ([-length(x)/2:-1,0:length(x)/2-1]).*(2*pi/(max(x) + dx));
        Vdat = ([-length(y)/2:-1,0:length(y)/2-1]).*(2*pi/(max(y) + dy));
       
        Fixed_coor_val = z(FCInd);
        f = squeeze(func(:,:,FCInd))';

        if WNUnitMode == 0
            c1 = 'k_x'; c2 = 'k_y';
            c1ttle = c1; c2ttle = c2;
        elseif WNUnitMode == 1
            c1 = 'k_x_pi'; c2 = 'k_y_pi';
            c1ttle = 'k_x/\pi'; c2ttle = 'k_y/\pi';
        elseif WNUnitMode == 2
            c1 = 'l_x'; c2 = 'l_y'; %l represents lambda here (i.e. wavelength)
            c1ttle = '\lambda_x'; c2ttle = '\lambda_y';
        else
            %If WNUnitMode number is wrong then just default to mode 0.
            c1 = 'k_x'; c2 = 'k_y';
            c1ttle = c1; c2ttle = c2;
        end
    
        pltname = char(pltname0 + "_" + c1 + c2);
        if AvFlag == 0
            ttle = sprintf('$%s(%s,%s)$ at $%s = %.3f$, $t = %.3f$', ...
            funcname, c1ttle, c2ttle, Fixed_coor, Fixed_coor_val, ncread(Dat,'time'));
        else
            %Title will still be different for power spectrum if averaging
            %is turned on
            ttle = sprintf('$\\langle %s(%s,%s) \\rangle_{z}$ at $t = %.3f$', ...
            funcname, c1ttle, c2ttle, ncread(Dat,'time'));
        end
        if WNUnitMode == 1
            xlab = '$k_x/\pi$';
            ylab = '$k_y/\pi$';          
            Hdat = Hdat./pi; Vdat = Vdat./pi;
        elseif WNUnitMode == 2
            xlab = '$\lambda_{x}$';
            ylab = '$\lambda_{y}$';
            h0 = (Hdat == 0); v0 = (Vdat == 0);
            %Remove kx and ky = 0 data so that wavelengths don't blow up
            Hdat(h0) = NaN; Vdat(v0) = NaN; f(v0,h0) = NaN;
            Hdat = (2*pi)./Hdat; Vdat = (2*pi)./Vdat;
            Hdat_unsorted = Hdat; Vdat_unsorted = Vdat;
            [Hdat, sortIdxH] = sort(Hdat_unsorted);
            [Vdat, sortIdxV] = sort(Vdat_unsorted);
            f = f(sortIdxV, sortIdxH); 
        else
            xlab = '$k_x$';
            ylab = '$k_y$';  
        end

    
    elseif strcmp(H_coor,'x') && strcmp(V_coor,'y')
        Fixed_coor = 'z';

        %Determine fixed coordinate value
        FCVec = z;
        if ischar(F_coor_Ind)
            if strcmp(F_coor_Ind,'mp')
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            elseif strcmp(F_coor_Ind,'end')
                %Use length of array to get the value at the end of the
                %array
                FCInd = length(FCVec);
            else 
                %Incorrect value entered, but just resorts to using mp by
                %default in this case.
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            end
        elseif isinteger(F_coor_Ind) == true
            %An integer for the index has been entered so use that
            FCInd = F_coor_Ind;
        elseif ischar(F_coor_Ind) == false && isinteger(F_coor_Ind) == false && isreal(F_coor_Ind) == true
            %Find the index of the number in the array that is closest to
            %the desired value
            diff = abs(F_coor_Ind - FCVec); %Find differences between the desired value and each value in the array
            [~,FCInd] = min(diff);
        end

        Hdat = x;
        Vdat = y;
        Fixed_coor_val = z(FCInd);
        if AvFlag == 0
            f = squeeze(func(:,:,FCInd))';
        else
            %Average over z
            Avf = DimCon2_3(Avz(func,x,y,z),nx,ny,nz,Fixed_coor);
            f = squeeze(Avf(:,:,FCInd))';
        end
    elseif strcmp(H_coor,'x') && strcmp(V_coor,'z')
        Fixed_coor = 'y';

        %Determine fixed coordinate value
        FCVec = y;
        if ischar(F_coor_Ind)
            if strcmp(F_coor_Ind,'mp')
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            elseif strcmp(F_coor_Ind,'end')
                %Use length of array to get the value at the end of the
                %array
                FCInd = length(FCVec);
            else 
                %Incorrect value entered, but just resorts to using mp by
                %default in this case.
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            end
        elseif isinteger(F_coor_Ind) == true
            %An integer for the index has been entered so use that
            FCInd = F_coor_Ind;
        elseif ischar(F_coor_Ind) == false && isinteger(F_coor_Ind) == false && isreal(F_coor_Ind) == true
            %Find the index of the number in the array that is closest to
            %the desired value
            diff = abs(F_coor_Ind - FCVec); %Find differences between the desired value and each value in the array
            [~,FCInd] = min(diff);
        end

        Hdat = x;
        Vdat = z;
        Fixed_coor_val = y(FCInd);
        if AvFlag == 0
            f = squeeze(func(:,FCInd,:))';
        else
            %Average over y
            Avf = DimCon2_3(Avy(func,x,y,z),nx,ny,nz,Fixed_coor);
            f = squeeze(Avf(:,FCInd,:))';
        end
    elseif strcmp(H_coor,'y') && strcmp(V_coor,'z')
        Fixed_coor = 'x';

        %Determine fixed coordinate value
        FCVec = x;
        if ischar(F_coor_Ind)
            if strcmp(F_coor_Ind,'mp')
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            elseif strcmp(F_coor_Ind,'end')
                %Use length of array to get the value at the end of the
                %array
                FCInd = length(FCVec);
            else 
                %Incorrect value entered, but just resorts to using mp by
                %default in this case.
                %Use mid-plane
                if mod(length(FCVec),2) == 0
                    %Even so just use N/2
                    FCInd = length(FCVec)/2;
                else
                    %Odd so find mid-point
                    FCInd = (length(FCVec) + 1)/2;
                end
            end
        elseif isinteger(F_coor_Ind) == true
            %An integer for the index has been entered so use that
            FCInd = F_coor_Ind;
        elseif ischar(F_coor_Ind) == false && isinteger(F_coor_Ind) == false && isreal(F_coor_Ind) == true
            %Find the index of the number in the array that is closest to
            %the desired value
            diff = abs(F_coor_Ind - FCVec); %Find differences between the desired value and each value in the array
            [~,FCInd] = min(diff);
        end

        Hdat = y;
        Vdat = z;
        Fixed_coor_val = x(FCInd);     
        if AvFlag == 0
            f = squeeze(func(FCInd,:,:))';
        else
            %Average over x
            Avf = DimCon2_3(Avx(func,x,y,z),nx,ny,nz,Fixed_coor);
            f = squeeze(Avf(FCInd,:,:))';
        end
    else
        %Incorrect configuration of coordinates
        disp('Incorrect coordinate configuration.')
        disp('Aborting.')
        AbFlag = 1;
    end

    if AbFlag == 0 && PSFlag == 0
        if AvFlag == 0
            pltname = char(pltname0 + "_" + H_coor + V_coor);   
            ttle = sprintf('$%s(%s,%s)$ at $%s = %.3f$, $t = %.3f$', ...
            funcname, H_coor, V_coor, Fixed_coor, Fixed_coor_val, ncread(Dat,'time'));
        else
            pltname = char("Av" + Fixed_coor + "_" + pltname0 + "_" + H_coor + V_coor); %Plot name will be written as 'Avx3_function(x1,x2)...' (e.g. average of ux over z would be 'Avz_ux(x,y)...')
            ttle = sprintf('$\\langle %s(%s,%s) \\rangle_{%s}$ at $t = %.3f$', ...
            funcname, H_coor, V_coor, Fixed_coor, ncread(Dat,'time'));
        end
        xlab = sprintf('$ %s $',H_coor);
        ylab = sprintf('$ %s $',V_coor);
    end

    if PSFlag == 1 && AvFlag == 0
        if round(Fixed_coor_val,2) < 1
            dectags = num2str(100*round(Fixed_coor_val,2));
            pltname = [pltname0,'_z0_',dectags,'_',c1,c2];
        else
            pltname = [pltname0,'_z1_0_',c1,c2];
        end
    end

    if ISFlag > 0
        Hdat = x;
        Vdat = y;
        zdat = z;
        xlab = sprintf('$ %s $','x');
        ylab = sprintf('$ %s $','y');
        zlab = sprintf('$ %s $','z');
        pltname = char(pltname0 + "_xyz");
        ttle = sprintf('$%s(%s,%s,%s)$ at $t = %.3f$',funcname, 'x', 'y', 'z', ncread(Dat,'time'));
    else
        zdat = 0; %Not relevant
        zlab = sprintf('$ %s $',''); %Not relevant
    end

    if (Norm_Flag == true) && (ISFlag == 0)
        %Only applies for 2D data. Does not apply for the 3D isovolume/
        %isosurface/ volume rendering plots.
        NormFactor = max(abs(f(:)));
        if NormFactor ~= 0
            %Only normalise if it is non-zero, otherwise it just skips the
            %normalisation.
            f = f./NormFactor;
            ttle = ['Normalised ',ttle];
            pltname = ['Normalised_',pltname];
        else
            %disp('Cannot normalise as maximum magnitude is 0.')
        end
    end
    
    pdat.f = f;
    pdat.func = func;
    pdat.Hdat = Hdat;
    pdat.Vdat = Vdat;
    pdat.xlab = xlab;
    pdat.ylab = ylab;
    pdat.ttle = ttle;
    pdat.pltname = pltname;
    pdat.AbFlag = AbFlag;
    pdat.PSFlag = PSFlag;
    pdat.zdat = zdat;
    pdat.zlab = zlab;
    
end
