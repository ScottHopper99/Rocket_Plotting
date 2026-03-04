%% 2D Dispersion Relation Calculation
function DRCalc(DataDirectory,SaveDirectory0,EFSnapNo,SnapsVec,AS,Lin_Dep_Time,Cont_No)
    
    import Calc.* %Import calculus package

    
    Summ = fullfile(DataDirectory,'summary.nc'); %Summary file
    if  EFSnapNo < 10
        Dat0 = fullfile(DataDirectory,['T16_00',num2str(EFSnapNo),'.nc']);
    elseif EFSnapNo < 100
        Dat0 = fullfile(DataDirectory,['T16_0',num2str(EFSnapNo),'.nc']);
    else
        Dat0 = fullfile(DataDirectory,['T16_',num2str(EFSnapNo),'.nc']);
    end
    
    SaveDirectory = fullfile(SaveDirectory0,'EF & EV Extraction');
    if AS == 1
        if ~exist(SaveDirectory, 'dir')    
            disp("Can't find save directory. Creating it.")
            mkdir(SaveDirectory);
        end
    end
    
    
    
    %Setup Space Vectors:
    xmax = ncreadatt(Summ,'/','xmax');
    ymax = ncreadatt(Summ,'/','ymax');
    zmax = 1;
    
    nx = size(ncread(Dat0,'U'),1);
    ny = size(ncread(Dat0,'U'),2);
    nz = size(ncread(Dat0,'U'),3);
    dx = xmax/nx;
    dy = ymax/ny;
    x = linspace(0,xmax-dx,nx);
    y = linspace(0,ymax-dy,ny);
    z = linspace(0,zmax,nz);
    
    
    %Import Variables:
    w0 = ncread(Dat0,'W'); %z flow for EF extraction
    W0_hat = fft2(w0);
    W0_hat = fftshift(W0_hat);
    
    %Write current sim time
    disp(['Time = ',num2str(ncread(Dat0,'time'))])
    t0 = ncread(Dat0,'time'); %Used as initial time for time averaging. (I.e. we assume that the initial snapshot is roughly the point at which linear behaviour sets in)
    

    
    
    kxvec = ([-length(x)/2:-1,0:length(x)/2-1]).*(2*pi/(max(x) + dx));
    kyvec = ([-length(y)/2:-1,0:length(y)/2-1]).*(2*pi/(max(y) + dy));
    


    NSNAPS = length(SnapsVec);
    ModeVec = zeros(length(kxvec),length(kyvec),NSNAPS);
    tvec = zeros(1,NSNAPS);

    

    for idx = 1:NSNAPS 
        n = SnapsVec(idx);
        if  n < 10
            Dat = fullfile(DataDirectory,['T16_00',num2str(n),'.nc']);
        elseif n < 100
            Dat = fullfile(DataDirectory,['T16_0',num2str(n),'.nc']);
        else
            Dat = fullfile(DataDirectory,['T16_',num2str(n),'.nc']);
        end
        uz = ncread(Dat,'W');
        tvec(idx) = ncread(Dat,'time');
        
        UZ_hat = fft2(uz);
        UZ_hat = fftshift(UZ_hat);
        
        EF_hat = mean(W0_hat .* conj(UZ_hat), 3);
        
        ModeVec(:,:,idx) = mean(UZ_hat .* conj(EF_hat), 3);
    end

    GR = (dfdt(real(log(ModeVec)),tvec,0));
    FQ = (dfdt(imag(log(ModeVec)),tvec,1));

     if ismember(t0,tvec)
        disp('Taking t0 to be the same time as that used to extract EF.')
        i0 = find(tvec==t0);
    else
        disp('Initial time not within time domain of snapshots allotted.')
        t0 = tvec(1,1);     
        i0 = 1;
        disp(['Setting t0 = ',num2str(t0)]) %Time of first snapshot
    end

    i1 = find(tvec <= Lin_Dep_Time, 1, 'last');
    t1 = tvec(i1); 

    
    GRt = mean(GR(:,:,i0:i1),3);
    FQt = mean(FQ(:,:,i0:i1),3);
                    

    figure
    %contourf(kxvec,kyvec,squeeze(GRt)',linspace(0,max(GRt(:))),Cont_No)
    surf(kxvec,kyvec,squeeze(GRt)')
    view(2);
    colorbar
    xlim([kxvec(1),kxvec(end)]);
    ylim([kyvec(1),kyvec(end)]);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Re(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t0),', ',num2str(t1),'$]$'],'Interpreter','latex')
    Autosave(AS,SaveDirectory,'GR_kx_ky')


    figure
    %contourf(kxvec,kyvec,squeeze(FQt)',linspace(min(FQt(:)),max(FQt(:)),Cont_No))
    surf(kxvec,kyvec,squeeze(FQt)')
    view(2);
    colorbar
    xlim([kxvec(1),kxvec(end)]);
    ylim([kyvec(1),kyvec(end)]);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Im(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t0),', ',num2str(t1),'$]$'],'Interpreter','latex')
    Autosave(AS,SaveDirectory,'FQ_kx_ky')







end


% First Partial Time Derivative
function df_dt = dfdt(f,t,k)
    nt = length(t);
    df_dt = zeros(size(f));
    
    for i = 1:nt-1
        if (f(:,:,i+1) - f(:,:,i)) > pi
            df_dt(:,:,1,i) = (f(:,:,i+1) - f(:,:,i) - 2*pi*k)/(t(i+1) - t(i));
        elseif (f(:,:,i+1) - f(:,:,i)) < -pi
            df_dt(:,:,i) = (f(:,:,i+1) - f(:,:,i) + 2*pi*k)/(t(i+1) - t(i));
        else
            df_dt(:,:,i) = (f(:,:,i+1) - f(:,:,i))/(t(i+1) - t(i));
        end
    end
    if (f(:,:,nt) - f(:,:,nt-1)) > pi
        df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1) - 2*pi*k)/(t(nt) - t(nt-1));
    elseif (f(:,:,nt) - f(:,:,nt-1)) < -pi
        df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1) + 2*pi*k)/(t(nt) - t(nt-1));
    else
        df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1))/(t(nt) - t(nt-1));
    end    
    
end
