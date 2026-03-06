%% 2D Dispersion Relation Calculation
function DRCalc(DataDirectory,SaveDirectory0,EFSnapNo,SnapsVec,AS,Lin_Dep_Time,CM,P,EFGen,BGFT,PSAmp)
    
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
    Power2D = Power2D./max(Power2D(:)); %Normalised power spectrum

    %Establish wavenumber vectors
    kxvec = ([-length(x)/2:-1,0:length(x)/2-1]).*(2*pi/(max(x) + dx));
    kyvec = ([-length(y)/2:-1,0:length(y)/2-1]).*(2*pi/(max(y) + dy));
    [KX, KY] = ndgrid(kxvec, kyvec);
   
    %Find time of the snapshot used to extract eigenfunction (i.e. the time
    %at which we are assuming linear instability first sets in)
    t0 = ncread(Dat0,'time'); 
    disp(['Time = ',num2str(t0)])
    
    


    NSNAPS = length(SnapsVec); %Number of snapshots provided in SnapsVec
    s = zeros(length(kxvec),length(kyvec),2); %Array for the two functions whose derivative we are integrating
    p = zeros(size(s)); %Power spectrum array (better for extracting gr, but s is needed to get fq)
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
        p(:,:,idx) = sum(abs(uz_hat).^2,3).*dz;
    end
    s0 = s(:,:,i_lower); %Lower limit
    s1 = s(:,:,i_upper); %Upper limit
    p0 = p(:,:,i_lower);
    p1 = p(:,:,i_upper);
    T = t_upper - t_lower; %Difference in time for averagig

    %Filter out noise
    s0(abs(s0) < 1e-10) = 1e-10;
    s1(abs(s1) < 1e-10) = 1e-10;
    p0(abs(p0) < 1e-10) = 1e-10;
    p1(abs(p1) < 1e-10) = 1e-10;


    sigma = log(s1./s0)./T; %Calculate eigenvalue sigma

    %Old system for GR. Uncomment to use. Current system of using power
    %spectrum is probably better.
    %GR = real(sigma); %Growth rate calculated from Re(sigma)
   
    GR = (log(p1./p0)./(2*T));
    FQ = imag(sigma); %Frequency
    %Impose masks to filter out modes that are consistently below a
    %threshold of PSAmp at each time, and therefore deemed as noise within
    %the system. (Be careful though, as being consistent proves it isn't
    %growing much, but it could also prove that it isn't transient, which
    %is what we'd expect from noise; instead, it could be a very slow instability mode).
    Mask = (p0./max(p0(:)) > PSAmp) & (p1./max(p1(:)) > PSAmp);
    GR(~Mask) = -inf; GRLowerLim = min(GR(Mask));
    FQ(~Mask) = -inf; FQLowerLim = min(FQ(Mask));


    [M, I] = max(GR(:));
    [ik0,il0] = ind2sub(size(GR),I);
	% If both wavenumbers are negative, look for their positive counterparts
	if kxvec(ik0) < 0 && kyvec(il0) < 0
		ik_pos = find(abs(kxvec - (-kxvec(ik0))) < 1e-8);
		il_pos = find(abs(kyvec - (-kyvec(il0))) < 1e-8);

		% Only proceed if the positive indices actually exist in the vector
		if ~isempty(ik_pos) && ~isempty(il_pos)
			% Check if growth rates match and frequencies are symmetric
			if abs(GR(ik0, il0) - GR(ik_pos, il_pos)) < 1e-8 && ...
			   abs(FQ(ik0, il0) + FQ(ik_pos, il_pos)) < 1e-8
				
				ik0 = ik_pos;
				il0 = il_pos;
			end
		end
	end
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
    if EFGen == true
        fprintf(fid, 'All eigenfunction plots produced are for this time and these wavenumbers too, with NN = %f\n',length(z));
    end
    fprintf(fid, ['Note that we have masked out modes for whom the normalised power spectrum is consistently below %f\n',PSAmp]);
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


    %Plot Power Spectrum
    figure
    idx = Power2D(:) > 1e-10;
    scatter(KX(idx), KY(idx), 50, Power2D(idx), 'filled');
    colorbar; colormap(CM);
    extraspacetol = (1 + 0.1);
    xlim([min(KX(idx)),max(KX(idx))].*extraspacetol);
    ylim([min(KY(idx)),max(KY(idx))].*extraspacetol);
    clim([0,1]);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title(['Normalised Power Spectrum of $\hat{u}_{z}$ at $t = $ ',num2str(t0)],'Interpreter','latex')
    Autosave(AS,SaveDirectory,'NormalisedPowerSpec_t0')

    
    idx = (GR > 0); 

    %GR Plot
    figure
    scatter(KX(idx), KY(idx), 50, GR(idx), 'filled');
    colorbar; colormap(CM);
    xlim([min(KX(idx)),max(KX(idx))].*extraspacetol);
    ylim([min(KY(idx)),max(KY(idx))].*extraspacetol);
    clim([GRLowerLim,max(GR(:))]);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Re(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t_lower),', ',num2str(t_upper),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'GR_kx_ky')

    %FQ Plot
    figure
    scatter(KX(idx), KY(idx), 50, FQ(idx), 'filled');
    colorbar; colormap(CM);
    xlim([min(KX(idx)),max(KX(idx))].*extraspacetol);
    ylim([min(KY(idx)),max(KY(idx))].*extraspacetol);
    clim([FQLowerLim,max(FQ(:))]);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Im(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(t_lower),', ',num2str(t_upper),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'FQ_kx_ky')


    

    %Full EF Generation
    if EFGen == true
        disp('Producing full eigenfunctions file.')
        EFG(Var0,P,kxvec,kyvec,x,y,z,t0,ik0,il0,SaveDirectory,AS,BGFT,CM);
    end



end

function EFG(V,P,kxvec,kyvec,x,y,z,t0,ik0,il0,SaveDir,AS,BGFT,CM)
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
    styles = {'-', '--', ':', '-.'}; % 4 styles

    PltNames = {'$Re(\hat{u}_{x})$', '$Im(\hat{u}_{x})$', '$Re(\hat{u}_{y})$', '$Im(\hat{u}_{y})$', '$Re(\hat{u}_{z})$', '$Im(\hat{u}_{z})$', ...
        '$Re(\hat{b}_{x})$', '$Im(\hat{b}_{x})$', '$Re(\hat{b}_{y})$', '$Im(\hat{b}_{y})$', '$Re(\hat{b}_{z})$', '$Im(\hat{b}_{z})$', ...
        '$Re(\hat{T})$', '$Im(\hat{T})$', '$Re(\hat{\rho})$', '$Im(\hat{\rho})$', ...
        "$Re(\hat{u}'_{x})$", "$Im(\hat{u}'_{x})$", "$Re(\hat{u}'_{y})$", "$Im(\hat{u}'_{y})$", ...
        "$Re(\hat{b}'_{x})$", "$Im(\hat{b}'_{x})$", "$Re(\hat{b}'_{y})$", "$Im(\hat{b}'_{y})$", "$Re(\hat{b}'_{z})$", "$Im(\hat{b}'_{z})$", ...
        "$Re(\hat{T}')$", "$Im(\hat{T}')$"};
    
    uinds = [1,2,17,18]; vinds = [3,4,19,20]; winds = [5,6];
    ainds = [7,8,21,22]; binds = [9,10,23,24]; cinds = [11,12,25,26];
    tinds = [13,14,27,28]; rinds = [15,16];

    figure
    hold on
    for i = 1:28
        % Rotate styles every 7 lines (28 / 4 = 7)
        styleIdx = mod(floor((i-1)/7), 4) + 1;
    
        plot(z, Y(i,:), ... %'Color', colours(i,:), ...
             'LineStyle', styles{styleIdx}, 'LineWidth', 1.1, ...
          'DisplayName', PltNames{i});
        colormap(CM);
    end

    lgd = legend('show');
    set(lgd, 'Interpreter', 'latex', ...
             'NumColumns', 4, ... 
             'Location', 'southoutside', ...
             'FontSize', 8); 
    
    xlabel('$z$', 'Interpreter', 'latex')
    hold off
    Autosave(AS,SaveDir,'AllEFs')


    %Flow Plots
    %ux
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,uinds,'ux');
    %uy
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,vinds,'uy');
    %uz
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,winds,'uz');

    %Field Plots
    %Bx
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,ainds,'Bx');
    %By
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,binds,'By');
    %Bz
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,cinds,'Bz');

    %Thermodynamic Plots
    %T
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,tinds,'T');
    %rho
    EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,rinds,'rho');


    function EFPlt(Y,z,AS,SaveDir,PltNames,styles,CM,EFInds,VN)
        figure
        hold on
        for idx = EFInds
            if mod(idx,2) == 0
                %Even number so it is imaginary
                stl = styles{2}; %Used dashed lines for imaginary parts
            else
                %Odd number so it is real
                stl = styles{1}; %Use solid lines for real parts
            end
            plot(z, Y(idx,:),'LineStyle',stl,'DisplayName', PltNames{idx});
        end
        xlabel('$z$','Interpreter','latex')
        legend('Interpreter','latex')
        colormap(CM);
        hold off
        Autosave(AS,SaveDir,[VN,'_EFs'])
    end






    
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
