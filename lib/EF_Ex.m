%% EF Extraction Function
function EF = EF_Ex(DataDirectory,SaveDirectory0,NRKDirectory,EFSnapNo,SnapsVec,AS,Wavenumber_Mode,Lin_Dep_Time,ModFlag)
    
    import Calc.* %Import calculus package
    
    if isdeployed
        % When running as an EXE
        basePath = fullfile(ctfroot, 'NRKData');
    else
        % When running in the MATLAB Editor
        basePath = NRKDirectory;
    end
    NRKDat = importdata(fullfile(basePath,'EFs.csv')); %Location of NRK EF data
    
    Summ = fullfile(DataDirectory,'summary.nc'); %Summary file
    if  EFSnapNo < 10
        Dat = fullfile(DataDirectory,['T16_00',num2str(EFSnapNo),'.nc']);
    elseif EFSnapNo < 100
        Dat = fullfile(DataDirectory,['T16_0',num2str(EFSnapNo),'.nc']);
    else
        Dat = fullfile(DataDirectory,['T16_',num2str(EFSnapNo),'.nc']);
    end
    
    %AS = 1; %Autosave: 1 -- On, 0 -- Off. Turns automatic saving of figures on or off. 
    SaveDirectory = fullfile(SaveDirectory0,'EF & EV Extraction');
    if AS == 1
        if ~exist(SaveDirectory, 'dir')    
            disp("Can't find save directory. Creating it.")
            mkdir(SaveDirectory);
        end
    end
    
    %Import Parameters:
    kappa = ncreadatt(Summ,'/','ck'); %Thermal diffusivity
    F = ncreadatt(Summ,'/','f'); %Field strength
    m = ncreadatt(Summ,'/','cm'); %Polytropic index
    gamma = ncreadatt(Summ,'/','gamma'); %Adiabatic index
    Pr = ncreadatt(Summ,'/','sigma'); %Prandtl number
    zeta = ncreadatt(Summ,'/','zeta'); %Inverse Roberts number
    Ta0 = ncreadatt(Summ,'/','tayl'); %Taylor number
    theta = ncreadatt(Summ,'/','theta'); %Temperature difference
    phi = ncreadatt(Summ,'/','psi'); %Latitude
    %S = ncreadatt(Summ,'/','shearamp'); %Shear strength (Old version)
    S = ncreadatt(Summ,'/','S'); %Shear strength
    Ra = ((m+1)*(theta^2)/(Pr*kappa*kappa*gamma))*(m + 1 - (m*gamma))*((1 + (0.5*theta))^((2*m) - 1)); %Calculating Rayleigh number from kappa
    Q = F/(zeta*Pr*kappa*kappa); %Calculating Chandrasekhar number from F
    
    %Setup Space Vectors:
    xmax = ncreadatt(Summ,'/','xmax');
    ymax = ncreadatt(Summ,'/','ymax');
    zmax = 1;
    
    nx = size(ncread(Dat,'U'),1);
    ny = size(ncread(Dat,'U'),2);
    nz = size(ncread(Dat,'U'),3);
    dx = xmax/nx;
    dy = ymax/ny;
    x = linspace(0,xmax-dx,nx);
    y = linspace(0,ymax-dy,ny);
    z = linspace(0,zmax,nz);
    
    
    %Import Variables:
    Bx = ncread(Dat,'Bx'); %x field
    By = ncread(Dat,'By'); %y field
    Bz = ncread(Dat,'Bz'); %z field
    ux = ncread(Dat,'U'); %x flow
    uy = ncread(Dat,'V'); %y flow
    uz = ncread(Dat,'W'); %z flow
    T = ncread(Dat,'T'); %Temperature
    rho = ncread(Dat,'R'); %Density
    
    EK = ncread(Summ,'kenergy'); %Kinetic energy
    EM = ncread(Summ,'menergy'); %Magnetic energy
    
    
    %Write current sim time
    disp(['Time = ',num2str(ncread(Dat,'time'))])
    t0 = ncread(Dat,'time'); %Used as initial time for time averaging. (I.e. we assume that the initial snapshot is roughly the point at which linear behaviour sets in)
    
    %% Horizontal Mode
    uz0 = zeros(nx,ny,nz);
    

    if Wavenumber_Mode == 0
        %Assume one whole wavelength fills the box
        kx = 2*pi/xmax;
        ky = 2*pi/ymax;
        disp('Assuming one wavelength fills the box.')
        disp('Wavenumbers:')
        disp(['kx = ',num2str(kx)])
        disp(['ky = ',num2str(ky)])
        %Write output to file
        fid = fopen(fullfile(SaveDirectory,'WN.txt'),'w');
        fprintf(fid, 'Assuming one wavelength fills the box.');
        fprintf(fid, 'Wavenumbers:');
        fprintf(fid, 'kx = %f\n', kx);
        fprintf(fid, 'ky = %f\n', ky); 
        fclose(fid);
    elseif Wavenumber_Mode == 1
        %Find wavenumber via Fourier transforms
        %Alternatively, find kx and ky using FFTs:

        %First integrate out the z dependence
        f_xy = zeros(nx,ny);
        for ix = 1:nx
            for iy = 1:ny
                f_xy(ix,iy) = ZInt(uz(ix,iy,:),z);
            end
        end
        

        F2D = abs(fft2(f_xy));       % 2D FFT
        % Find the peak
        [~, ind] = max(F2D(:));
        [kx_ind, ky_ind] = ind2sub(size(F2D), ind);


        K = (0:nx-1)*(2*pi/xmax); 
        L = (0:ny-1)*(2*pi/ymax); 
        
        % Correct for FFT wrapping (frequencies > Nyquist are negative)
        if kx_ind > nx/2 + 1
            kx = K(kx_ind) - nx*(2*pi/xmax);  % Wrap to negative frequency
        else
            kx = K(kx_ind);
        end
        
        if ky_ind > ny/2 + 1
            ky = L(ky_ind) - ny*(2*pi/ymax);
        else
            ky = L(ky_ind);
        end
        
        disp('Calculating wavenumbers via Fourier transform.')
        disp('Wavenumbers:')
        disp(['kx = ',num2str(kx)])
        disp(['ky = ',num2str(ky)])
        %Write output to file
        fid = fopen(fullfile(SaveDirectory,'WN.txt'),'w');
        fprintf(fid, 'Calculating wavenumbers via Fourier transform.');
        fprintf(fid, 'Wavenumbers:');
        fprintf(fid, 'kx = %f\n', kx);
        fprintf(fid, 'ky = %f\n', ky); 
        fclose(fid);

%         figure
%         surf(K,L,F2D')


    else
        %Manually define values of kx and ky
        kx = 0.477;
        ky = 4.688;

        disp('Manually defining wavenumbers.')
        disp('Wavenumbers:')
        disp(['kx = ',num2str(kx)])
        disp(['ky = ',num2str(ky)])     
        %Write output to file
        fid = fopen(fullfile(SaveDirectory,'WN.txt'),'w');
        fprintf(fid, 'Manually defining wavenumbers.');
        fprintf(fid, 'Wavenumbers:');
        fprintf(fid, 'kx = %f\n', kx);
        fprintf(fid, 'ky = %f\n', ky); 
        fclose(fid);
    end

    



for ix = 1:nx
    for iy = 1:ny
        for iz = 1:nz
            uz0(ix,iy,iz) = (exp(1j*kx*x(ix))*exp(1j*ky*y(iy))); %Desired behaviour for uz eigenfunction. 
        end
    end
end
    



    for ix = 1:nx
        for iy = 1:ny
            for iz = 1:nz
                uz0(ix,iy,iz) = (exp(1j*kx*x(ix))*exp(1j*ky*y(iy))); %Desired behaviour for uz eigenfunction. 
            end
        end
    end
    
    
    A = uz.*conj(uz0); %Multiplying by conjugate to make use of normalisation
    %Plot initial P3D EFs
    EF = squeeze(mean(mean(A,2),1)); %Basically integrating over x and y and then dividing by box size to get average of ||^2 of horizontally-dependent functions, leaving behind a function of z (at thiz fixed t)
    figure
    plot(z,real(EF),'DisplayName','$Re(u_z)$')
    hold on
    plot(z,imag(EF),'DisplayName','$Im(u_z)$')
    title('Initial P3D EFs')
    subtitle(['Simulation Time = ',num2str(ncread(Dat,'time'))])
    legend('Interpreter','latex')
    xlabel('$z$','Interpreter','latex')
    Autosave(AS,SaveDirectory,'InitialP3DEFs')
    
    
    if ModFlag == 1
        %Load in NRK Data
        Z = NRKDat(:,1);
        g = NRKDat(:,2:end);
        N = length(Z);
    
        Wr = g(:,5);
        Wi = g(:,6);
        
        %Plot NRK EFs
        figure
        plot(z,Wr,'DisplayName','$Re(u_z)$')
        hold on
        plot(z,Wi,'DisplayName','$Im(u_z)$')
        title('Initial NRK EFs')
        legend('Interpreter','latex')
        xlabel('$z$','Interpreter','latex')
        Autosave(AS,SaveDirectory,'InitialNRKEFs')
        
        R1 = Wr; %NRK Re(uz)
        R2 = real(EF); %P3D Re(uz)
        I1 = Wi; %NRK Im(uz)
        I2 = imag(EF); %P3D Im(uz)
        
        % %Checking |uz| is the same for both NRK and P3D results
        %Normalised to the maximum of Re(uz) in each case
        figure
        NRK_uz2 = ((Wr).^2 + (Wi).^2);
        P3D_uz2 = (real(EF)).^2 + (imag(EF)).^2;
        plot(z,NRK_uz2./max(abs(NRK_uz2))) %NRK EFs
        hold on
        plot(z,P3D_uz2./max(abs(P3D_uz2))) %P3D EFs
        title('$|u_z|^2$ For Initial NRK and P3D EFs (Normalised to Peaks)','Interpreter','latex')
        subtitle(['Simulation Time = ',num2str(ncread(Dat,'time'))])
        legend('NRK', 'P3D')
        xlabel('$z$','Interpreter','latex')
        Autosave(AS,SaveDirectory,'Normalised_Mod_uz2')
        
        %Varying phase angle between 0 and 2pi and integrating to get the angle
        %which minimises the difference between the two EF shapes
        psi_vec = linspace(0,2*pi,500);
        fpvec = zeros(size(psi_vec));
        for i = 1:length(psi_vec)
            psi = psi_vec(i);
            fpvec(i) = ZInt((R1.*R2 + I1.*I2).*cos(psi) + (R1.*I2 - I1.*R2).*sin(psi),z); %I think this is only the real part of the inner product though
        end
        psi0 = psi_vec(find(fpvec == max(fpvec))) %The phase angle that does it
        figure
        plot(psi_vec,fpvec)
        hold on
        plot(psi0,max(fpvec),'Marker','x','Color','red')
        xlabel('$\psi$','Interpreter','latex')
        ylabel('$f(\psi)$','Interpreter','latex')
        title('$Re(f)$ as a function of $\psi$','Interpreter','latex')
        subtitle(['Simulation Time = ',num2str(ncread(Dat,'time'))])
        Autosave(AS,SaveDirectory,'f_of_psi')
        
        
        %Modify P3D's uz to look like NRK's:    
        f2 = (R2 + 1j.*I2).*exp(-1j*psi0); %Convert P3D EFs to their new form which better matches the form of the NRK EFs
        f2 = f2./max(abs(real(f2))); %Normalise
        figure
        %Here, we are plotting P3D uz*exp(-ipsi0) instead of P3D uz now as this
        %factor will bring our P3D solution as close to the NRK solution as
        %possible.
        plot(z,real(f2),'DisplayName','Phase-shifted P3D $Re(\hat{u}_z)$',LineStyle='-',LineWidth=3.0,Color=[0,0,1])
        hold on
        plot(z,imag(f2),'DisplayName','Phase-shifted P3D $Im(\hat{u}_z)$',LineStyle='-',LineWidth=3.0,Color=[1,0,0])
        plot(z,R1./max(abs(R1)),'LineStyle',"none",'DisplayName','NRK $Re(\hat{u}_z)$',Marker='square',MarkerIndices=1:2:N,MarkerSize=8.0,Color=[0.07 0.62 1.0])
        plot(z,I1./max(abs(R1)),'LineStyle',"none",'DisplayName','NRK $Im(\hat{u}_z)$',Marker='diamond',MarkerIndices=1:2:N,MarkerSize=8.0,Color=[1.0 0.41 0.16])
        title('NRK vs Modified P3D $u_z$ EFs','Interpreter','latex')
        subtitle(['EFs Extracted from $t = $ ',num2str(ncread(Dat,'time')),', $\psi_0$ = ',num2str(psi0)],'Interpreter','latex')  %t_0 is the time within the simulation at which the snapshot used to extract EFs was taken.
        xlabel('$z$','Interpreter','latex')
        legend('Interpreter','latex')
        Autosave(AS,SaveDirectory,'uz_EFs')
        
        Final_Sim_EF = f2; %P3D EFs in form which is similar to their NRK counterparts
    else
        %No modification of EFs to look like NRK EFs
        Final_Sim_EF = EF;
    end
    
    
    %% Amplitude Time Series Calculator
    uz1 = zeros(nx,ny,nz);
    for ix = 1:nx
        for iy = 1:ny
            for iz = 1:nz
                uz1(ix,iy,iz) = exp(1j*kx*x(ix))*exp(1j*ky*y(iy))*Final_Sim_EF(iz,1); %Desired behaviour for uz eigenfunction
            end
        end
    end
    
    NSNAPS = length(SnapsVec);
    
    ModeVec = zeros(1,NSNAPS);
    tvec = zeros(1,NSNAPS);
    
    %i0 = 1;
    j = 1;
    for i = SnapsVec
        if i < 10
            Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
        elseif i < 100
            Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
        else
            Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
        end 
    
        
        %Import P3D uz
        uz = ncread(Dat,'W');

        g0 = MVInt(uz.*conj(uz1),x,y,z); %Using normalisation (i.e. integrate uz times the complex conjuigate of its spatial functions) to isolate and integrate out all spatial dependence
           
        ModeVec(1,j) = g0; %Save g(t0) in time series for g(t) (AKA ModeVec). [See writeup for what exactly g(t) means]
        tvec(1,j) = ncread(Dat,'time');
    
        j = j+1;
        %if ncread(Dat,'time') == t0
        %    i0 = j;
        %end
    
    end
    
    %Plot time series of mode amplitude
    figure
    plot(tvec,real(ModeVec),'DisplayName','$Re(g(t))$')
    hold on
    plot(tvec,imag(ModeVec),'DisplayName','$Im(g(t))$')
    xlabel('$t$','Interpreter','latex')
    legend('Interpreter','latex')
    title(['$g(t)$ for $k_x = $ ',num2str(kx),', $k_y = $ ',num2str(ky)],'Interpreter','latex')
    Autosave(AS,SaveDirectory,'g')
    %% GR Calculator
    figure
    plot(tvec,real(ModeVec./abs(ModeVec)))
    hold on
    plot(tvec,imag(ModeVec./abs(ModeVec)))
    xlabel('t')
    legend('Re(g/|g|)','Im(g/|g|)')
    Autosave(AS,SaveDirectory,'g_Modg')
    
    GR = (dt(real(log(ModeVec)),tvec,0));
    FQ = (dt(imag(log(ModeVec)),tvec,1));


    if ismember(t0,tvec)
        disp('Taking t0 to be the same time as that used to extract EF.')
    else
        disp('Initial time not within time domain of snapshots allotted.')
        t0 = tvec(1,1);     
        disp(['Setting t0 = ',num2str(t0)]) %Time of first snapshot
    end

    i1 = find(tvec <= Lin_Dep_Time, 1, 'last');
    if i1 == NSNAPS
        t1 = tvec(i1-1);    %Set t1 to tvec((i1 = NSNAPS) - 1) so that last point isn't used or else we will end up not being able to compute time average.
        disp('Linear departure time not within time domain of snapshots allotted.')
        disp(['Setting t1 = ',num2str(t1)])
    else
        t1 = tvec(i1);
    end
    
    
    GRt = TimeAv(GR,tvec,t0,t1);
    FQt = TimeAv(FQ,tvec,t0,t1);

    if ModFlag == 1
        %NRK Values
        if ~exist(fullfile(NRKDirectory,'EV.spl'), 'file')    
            disp("Can't find eigenvalue data. Skipping NRK EV plotting.")
            NRKEV_Flag = false;
        else
            fl = readlines(fullfile(NRKDirectory,'EV.spl'));
            format long
            ExpectedGR = sscanf(fl(2), '%e');
            ExpectedFQ = sscanf(fl(5), '%e');
            NRKEV_Flag = true;
        end
    else
        %No NRK data
        NRKEV_Flag = false;
    end

    %Plot GR
    figure
    plot(tvec,GR,'LineStyle','-','Color','blue','DisplayName','$Re(s(t))$',LineWidth=1.0)
    hold on
    xlabel('$t$','Interpreter','latex')
    if NRKEV_Flag == true
        plot(tvec,ExpectedGR.*ones(size(real(GR))),'LineStyle','--','Color',[0.07 0.62 1.0],'DisplayName','NRK $\gamma$','LineWidth',3.0)
    end

    plot(tvec,GRt.*ones(size(real(GR))),'LineStyle','-','Color',[0.15 0.15 0.15],'DisplayName','P3D $\gamma$','LineWidth',2.0)
    legend('Location','best','Interpreter','latex')
    title('Re(s) Time Series')
    %subtitle(['(Time averaging info: t_0 = ',num2str(t0),', t1 = ',num2str(t1),', tol = ',num2str(tol),')'])
    subtitle(['(Time Averaging Limits: $t_0$ = ',num2str(t0),', $t_0 + T$ = ',num2str(t1),')'],'Interpreter','latex')
    xlim([min(tvec),tvec(end-1)]) %Only plots up to tvec(end-1) because the derivatives we have calculated are not accurate for this end point so we don't want to see the final point which assumes that the end point is the same as the point before it (i.e. ds/dt is 0 here)
    hold off
    Autosave(AS,SaveDirectory,'Re_s_GR')    
    

    %Plot FQ
    figure
    plot(tvec,FQ,'LineStyle','-','Color','red','DisplayName','$Im(s(t))$',LineWidth=1.0)
    hold on
    xlabel('$t$','Interpreter','latex')
    if NRKEV_Flag == true
        plot(tvec,ExpectedFQ.*ones(size(real(FQ))),'LineStyle','--','Color',[1.0 0.41 0.16],'DisplayName','NRK $\omega$','LineWidth',3.0)
    end

    plot(tvec,FQt.*ones(size(real(FQ))),'LineStyle','-','Color',[0.15 0.15 0.15],'DisplayName','P3D $\omega$','LineWidth',2.0)
    legend('Location','best','Interpreter','latex')
    title('Im(s) Time Series')
    %subtitle(['(Time averaging info: t_0 = ',num2str(t0),', t1 = ',num2str(t1),', tol = ',num2str(tol),')'])
    subtitle(['(Time Averaging Limits: $t_0$ = ',num2str(t0),', $t_0 + T$ = ',num2str(t1),')'],'Interpreter','latex')
    xlim([min(tvec),tvec(end-1)]) %Only plots up to tvec(end-1) because the derivatives we have calculated are not accurate for this end point so we don't want to see the final point which assumes that the end point is the same as the point before it (i.e. ds/dt is 0 here)
    hold off
    Autosave(AS,SaveDirectory,'Im_s_FQ')    


end