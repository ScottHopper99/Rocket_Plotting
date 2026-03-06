%% 2D Dispersion Relation Calculation
function DRCalc(DataDirectory,SaveDirectory0,EFSnapNo,SnapsVec,AS,Lin_Dep_Time,Cont_No,CM,P,EFGen,BGFT,Custom_HVLims,Custom_HVLimits,CustomVLims)
    
    import Calc.* %Import calculus package

    
    Summ = fullfile(DataDirectory,'summary.nc'); %Summary file
    if  EFSnapNo < 10
        Dat0 = fullfile(DataDirectory,['T16_00',num2str(EFSnapNo),'.nc']);
    elseif EFSnapNo < 100
        Dat0 = fullfile(DataDirectory,['T16_0',num2str(EFSnapNo),'.nc']);
    else
        Dat0 = fullfile(DataDirectory,['T16_',num2str(EFSnapNo),'.nc']);
    end
    
    SaveDirectory = fullfile(SaveDirectory0,'EF & EV Extraction','DR Extraction');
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
    
    dz = z(2) - z(1);


    %Import variables at t0:
    Bx0 = ncread(Dat0,'Bx'); %x field
    By0 = ncread(Dat0,'By'); %y field
    Bz0 = ncread(Dat0,'Bz'); %z field
    ux0 = ncread(Dat0,'U'); %x flow
    uy0 = ncread(Dat0,'V'); %y flow
    uz0 = ncread(Dat0,'W'); %z flow
    T0 = ncread(Dat0,'T'); %Temperature
    rho0 = ncread(Dat0,'R'); %Density
    
    Var0 = struct('ux', ux0, 'uy', uy0, 'uz', uz0, 'Bx', Bx0, 'By', By0, 'Bz', Bz0, 'rho', rho0, 'T', T0);
    
    w0 = uz0; %Variable from which EFs are used to extract eigenvalue (typically uz has worked best in the past, so that's what we use here)
    w0_hat = fftshift(fftshift(fft2(w0),1),2);

    Power2D = mean(abs(w0_hat).^2, 3); %Power spectrum at t0

    %Establish wavenumber vectors
    kxvec = ([-length(x)/2:-1,0:length(x)/2-1]).*(2*pi/(max(x) + dx));
    kyvec = ([-length(y)/2:-1,0:length(y)/2-1]).*(2*pi/(max(y) + dy));
    
    %Find time of the snapshot used to extract eigenfunction (i.e. the time
    %at which we are assuming linear instability first sets in)
    t0 = ncread(Dat0,'time'); 
    disp(['Time = ',num2str(t0)])
    
    


    NSNAPS = length(SnapsVec); %Number of snapshots provided in SnapsVec
    s = zeros(length(kxvec),length(kyvec),2); %Array for the two functions whose derivative we are integrating
    tvec = zeros(1,NSNAPS); %Array of times for each snapshot provided in SnapsVec

    %Produce tvec
    for idx = 1:NSNAPS 
        n = SnapsVec(idx);
        if  n < 10
            Dat = fullfile(DataDirectory,['T16_00',num2str(n),'.nc']);
        elseif n < 100
            Dat = fullfile(DataDirectory,['T16_0',num2str(n),'.nc']);
        else
            Dat = fullfile(DataDirectory,['T16_',num2str(n),'.nc']);
        end
        tvec(idx) = ncread(Dat,'time');
    end

    %Check whether our initial mode from which we extracted w0_hat is in the array of snapshots specified.
    %If so, then we use its time as a lower limit for our integration time. If not,
    %then we use the time of the earliest snapshot provided.
    if ismember(t0,tvec)
       disp('Taking t0 to be the same time as that used to extract EF.')
       i_lower = find(tvec==t0);
       t_lower = t0;
    else
       disp('Initial time not within time domain of snapshots allotted.')
       t_lower = tvec(1,1);     
       i_lower = 1;
       disp(['Integrating from t = ',num2str(t_lower)]) %Time of first snapshot
    end

    %Check whether our desired time for the upper limit of our integration
    %is within the snapshot array specified. If so, then it finds the index
    %of the snapshot that gives us this time. If not, then it simply sets
    %the upper bound of the integration as the final snapshot in the array.
    i_upper = find(tvec <= Lin_Dep_Time, 1, 'last');
    t_upper = tvec(i_upper); 

    %As we are performing an integral of a derivative of a function, we can
    %simply just evaluate the difference in that function at the upper and
    %lower bounds of the integral and divide by the difference in time to
    %get the time average
    for idx = [i_lower,i_upper]
        n = SnapsVec(idx);
        if  n < 10
            Dat = fullfile(DataDirectory,['T16_00',num2str(n),'.nc']);
        elseif n < 100
            Dat = fullfile(DataDirectory,['T16_0',num2str(n),'.nc']);
        else
            Dat = fullfile(DataDirectory,['T16_',num2str(n),'.nc']);
        end
        uz = ncread(Dat,'W');
        uz_hat = fftshift(fftshift(fft2(uz),1),2);
        s(:,:,idx) = sum(uz_hat.*conj(w0_hat),3).*dz; 
    end
    g0 = s(:,:,i_lower); %Lower limit
    g1 = s(:,:,i_upper); %Upper limit
    T = t_upper - t_lower; %Difference in time for averagig

    %Clean noise from g0 and g1
    g0(abs(g0) < 1e-10) = 1e-10;
    g1(abs(g1) < 1e-10) = 1e-10;


    sigma = log(g1./g0)./T; %Calculate eigenvalue sigma

    GR = real(sigma); %Growth rate
    FQ = imag(sigma); %Frequency

    %Establish a threshold such that modes that had weak power in the power 
    %spectrum derived from w0_hat are ignored. This is because we assume
    %that at the time of w0_hat, the system should be sufficiently linear
    %that any modes with weak power must simply be noise here. It is not
    %obvious how high the threshold should be, but 0.01*max(PowerSpectrum)
    %is probably sufficient. It can be adjusted however if need be. It
    %should be noted though that this does mean we are risking losing slow
    %growing modes with a weak presence at the time of w0_hat, so be
    %careful of this!
    PowerThreshold = 0.01 * max(Power2D(:)); 
                                         
    Mask = Power2D > PowerThreshold; %Mask for filtering low-power modes

    GR(~Mask) = 0; %Impose mask to filter out low-power modes

    %In order to prioritise strictly positive wavenumbers, we ensure MATLAB
    %finds them first by flipping our arrays
    GRFlip = rot90(GR,2);
    kxflip = fliplr(kxvec);
    kyflip = fliplr(kyvec);
    [M, I] = max(GRFlip(:));
    [ik0flip,il0flip] = ind2sub(size(GRFlip),I);
    ik0 = find(kxvec == kxflip(ik0flip));
    il0 = find(kyvec == kyflip(il0flip));
    disp('Fastest-Growing Mode:')
    disp(['GR = ',num2str(M)])
    disp(['FQ = ',num2str(FQ(ik0,il0))])
    disp(['kx = ',num2str(kxvec(ik0))])
    disp(['ky = ',num2str(kyvec(il0))])
    fid = fopen(fullfile(SaveDirectory,'FGM.txt'),'w');
    fprintf(fid, 'GR = %f\n', (M));
    fprintf(fid, 'FQ = %f\n', (FQ(ik0,il0))); 
    fprintf(fid, 'kx = %f\n', (kxvec(ik0)));
    fprintf(fid, 'ky = %f\n', (kyvec(il0)));
    fprintf(fid, '(Marked by magenta dot on plots)');
    fprintf(fid, ['Note that modes that had power less than %f\n',PowerThreshold,' at t = %f\n',t0,' were filtered out, so be mindful that important modes could be misisng.']);
    fclose(fid);


    %Plot uz eigenfunctions at FGM at t0
    EF_FGM = squeeze(w0_hat(ik0,il0,:));
    figure
    plot(z,real(EF_FGM),'DisplayName','$Re(\hat{u}_{z})$')
    hold on
    plot(z,imag(EF_FGM),'DisplayName','$Im(\hat{u}_{z})$') 
    xlabel('$z$','Interpreter','latex')
    title(['$\hat{u}_{z}$ Eigenfunctions For $k_{x} = $ ',num2str(kxvec(ik0)),', $k_{y} = $ ',num2str(kyvec(il0))],'Interpreter','latex')
    subtitle(['$t_0 = $ ',num2str(t0)],'Interpreter','latex')
    legend('Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'EF_FGM')

    %Establish x and y axis limits for contour plots
    if Custom_HVLims == true
        disp('Using custom limits specified for snapshot plotting.')
        disp('Make sure they were defined for reciprocal space and fall within the kx and ky domains defined here.')
        XL = Custom_HVLimits;
        YL = CustomVLims;
    else
        XL = [kxvec(1), kxvec(end)];
        YL = [kyvec(1), kyvec(end)];
    end

    %Plot Power Spectrum
    figure
    contourf(kxvec,kyvec,Power2D')
    colorbar
    colormap(CM)
    xlim(XL);
    ylim(YL);
    xlabel('$k_{x}$','Interpreter','latex')
    xlabel('$k_{y}$','Interpreter','latex')
    title(['Power Spectrum of $\hat{u}_{z}$ at $t = $ ',num2str(t0)],'Interpreter','latex')
    Autosave(AS,SaveDirectory,'PowerSpec')


    %GR Plot
    figure
    levs = linspace(1e-10, max(GR(:)), Cont_No);
    contourf(kxvec,kyvec,squeeze(GR)',levs)
    hold on
    plot(kxvec(ik0),kyvec(il0),'.','MarkerSize',16.0,'Color','magenta') %Mark maximum
    colorbar
    colormap(CM)
    if max(GR(:))>1e-10
        clim([1e-10,max(GR(:))])
    else
        %No clim set as there are no upper and lower bounds or max of GR is
        %negative.
    end
    xlim(XL);
    ylim(YL);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Re(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t_lower),', ',num2str(t_upper),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'GR_kx_ky')

    %FQ Plot
    figure
    contourf(kxvec,kyvec,squeeze(FQ)',Cont_No)
    hold on
    plot(kxvec(ik0),kyvec(il0),'.','MarkerSize',16.0,'Color','magenta')
    colorbar
    colormap(CM)
    if min(FQ(:))~=max(FQ(:))
        clim([min(FQ(:)),max(FQ(:))])
    else
        %No clim set as there are no upper and lower bounds
    end
    xlim(XL);
    ylim(YL);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Im(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t_lower),', ',num2str(t_upper),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'FQ_kx_ky')


    

    %Full EF Generation
    if EFGen == true
        disp('Producing full eigenfunctions file.')
        EFG(Var0,P,kxvec,kyvec,x,y,z,t0,ik0,il0,SaveDirectory,AS,BGFT);
    end



end

function EFG(V,P,kxvec,kyvec,x,y,z,t0,ik0,il0,SaveDir,AS,BGFT)
    %Produces EFs from all variables for use in NRK (for the
    %fastest-growing mode)

    import Calc.* %Import calculus package


    %Background State Functions
    [U0,A0,C0,rho0,T0] = BG(P,BGFT,x,y,z,t0,V);

    %Import Variables
    ux = V.ux; uy = V.uy; uz = V.uz; 
    Bx = V.Bx; By = V.By; Bz = V.Bz;
    rho = V.rho; T = V.T;

    %Isolate Perturbations
    u = ux - U0; v = uy; w = uz;
    A = Bx - A0; B = By; C = Bz - C0;
    t = T - T0; r = rho - rho0;

    %Construct array of perturbations
    Y0 = cat(4, u, v, w, A, B, C, t, r);

    %Fourier transform
    Yhat_kxky = fftshift(fftshift(fft2(Y0),1),2);

    %Locate the desired mode
    Yhat = squeeze(Yhat_kxky(ik0,il0,:,:));

    %Extract individual EFs 
    uh = Yhat(:, 1);
    vh = Yhat(:, 2);
    wh = Yhat(:, 3);
    Ah = Yhat(:, 4);
    Bh = Yhat(:, 5);
    Ch = Yhat(:, 6);
    th = Yhat(:, 7);
    rh = Yhat(:, 8);

    %Find required derivatives
    duh = dz(uh,z); dvh = dz(vh,z); 
    dAh = dz(Ah,z); dBh = dz(Bh,z); dCh = dz(Ch,z);
    dth = dz(th,z);

    %Recombine everything into a single array
    Yhfull = cat(2,uh,vh,wh,Ah,Bh,Ch,th,rh,duh,dvh,dAh,dBh,dCh,dth);

    %Split into real and imaginary parts
    Yhr = real(Yhfull);
    Yhi = imag(Yhfull);




    %Combine real and imaginary components into a single array
    Y = zeros(28,length(z));
    % Assign all real components to odd rows (1, 3, 5, ..., 27)
    Y(1:2:27, :) = Yhr';
    % Assign all imaginary components to even rows (2, 4, 6, ..., 28)
    Y(2:2:28, :) = Yhi';
    
    Yfin = [z; Y]'; %Add z array onto EF array so we may use it in NRK as an INTIIALEFs.csv file

    %Write to file
    writematrix(Yfin,fullfile(SaveDir,'INITIALEFs.csv')) %Save data as an INITIALEFs.csv file so it is ready for use with NRK
    disp('P3D eigenfunctions calculated and saved to INITIALEFs.csv with resolution:')
    disp(['NN = ',num2str(length(z))])
    disp(['Extracted from data at t = ',num2str(t0),', assuming wavenumbers:'])
    disp(['kx = ',num2str(kxvec(ik0))])
    disp(['ky = ',num2str(kyvec(il0))])

    
    %Plot
    colours = jet(28);  % Create a 28-colour map
    styles = {'-', '--', ':', '-.'}; % 4 styles

    PltNames = {'$Re(\hat{u}_{x})$', '$Im(\hat{u}_{x})$', '$Re(\hat{u}_{y})$', '$Im(\hat{u}_{y})$', '$Re(\hat{u}_{z})$', '$Im(\hat{u}_{z})$', ...
        '$Re(\hat{b}_{x})$', '$Im(\hat{b}_{x})$', '$Re(\hat{b}_{y})$', '$Im(\hat{b}_{y})$', '$Re(\hat{b}_{z})$', '$Im(\hat{b}_{z})$', ...
        '$Re(\hat{T})$', '$Im(\hat{T})$', '$Re(\hat{\rho})$', '$Im(\hat{\rho})$', ...
        "$Re(\hat{u}'_{x})$", "$Im(\hat{u}'_{x})$", "$Re(\hat{u}'_{y})$", "$Im(\hat{u}'_{y})$", ...
        "$Re(\hat{b}'_{x})$", "$Im(\hat{b}'_{x})$", "$Re(\hat{b}'_{y})$", "$Im(\hat{b}'_{y})$", "$Re(\hat{b}'_{z})$", "$Im(\hat{b}'_{z})$", ...
        "$Re(\hat{T}')$", "$Im(\hat{T}')$"};
    
    figure
    hold on
    for i = 1:28
        % Rotate styles every 7 lines (28 / 4 = 7)
        styleIdx = mod(floor((i-1)/7), 4) + 1;
    
        plot(z, Y(i,:), 'Color', colours(i,:), ...
             'LineStyle', styles{styleIdx}, 'LineWidth', 1.1, ...
          'DisplayName', PltNames{i});
    end

    lgd = legend('show');
    set(lgd, 'Interpreter', 'latex', ...
             'NumColumns', 4, ... 
             'Location', 'southoutside', ...
             'FontSize', 8); 
    
    xlabel('$z$', 'Interpreter', 'latex')
    Autosave(AS,SaveDir,'AllEFs')



    
    function dfdz = dz(f,z)
        %First derivative
        nz = length(z);
    
        dfdz = zeros(size(f));
        
        dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
    
        for iz = 3:nz-2
            dfdz(iz) = (-(1/12).*f(iz+2) + (2/3).*f(iz+1) - (2/3).*f(iz-1) + (1/12).*f(iz-2))./(dz);
        end
        %Use 3rd order forward difference for first 2 points
        dfdz(1) = ((1/3).*f(4) - (3/2).*f(3) + 3.*f(2) - (11/6).*f(1))./(dz);
        dfdz(2) = ((1/3).*f(5) - (3/2).*f(4) + 3.*f(3) - (11/6).*f(2))./(dz);
        %Use 3rd order backward difference for last 2 points
        dfdz(nz-1) = ((-1/3).*f(nz-4) + (3/2).*f(nz-3) - 3.*f(nz-2) + (11/6).*f(nz-1))./(dz);
        dfdz(nz) = ((-1/3).*f(nz-3) + (3/2).*f(nz-2) - 3.*f(nz-1) + (11/6).*f(nz))./(dz);
    end




end