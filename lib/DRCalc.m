%% 2D Dispersion Relation Calculation
function DRCalc(DataDirectory,SaveDirectory0,EFSnapNo,SnapsVec,AS,Lin_Dep_Time,Cont_No,CM,AutoCrop,P,EFGen,BGFT)
    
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
    %w0_hat = w0_hat./max(abs(w0_hat(:))); %Normalise

    Power2D = mean(abs(w0_hat).^2, 3); 

    %Write current sim time
    disp(['Time = ',num2str(ncread(Dat0,'time'))])
    t0 = ncread(Dat0,'time'); %Used as initial time for time averaging. (I.e. we assume that the initial snapshot is roughly the point at which linear behaviour sets in)
    

    

    kxvec = ((0:nx-1) - nx/2) * (2*pi/xmax); 
    kyvec = ((0:ny-1) - ny/2) * (2*pi/ymax);
    


    NSNAPS = length(SnapsVec);
    ModeVec = zeros(length(kxvec),length(kyvec),NSNAPS);
    tvec = zeros(1,NSNAPS);

    wx = hann(nx);
    wy = hann(ny);
    [Wx, Wy] = meshgrid(wy, wx); % Note: meshgrid swaps dimensions
    Window2D = Wx .* Wy;
    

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
        uz_windowed = uz .* Window2D;
        uz_hat = fftshift(fftshift(fft2(uz_windowed), 1), 2);
        %uz_hat = fftshift(fftshift(fft2(uz),1),2);
        ModeVec(:,:,idx) = sum(uz_hat.*conj(w0_hat),3).*dz; 
    end



     if ismember(t0,tvec)
        disp('Taking t0 to be the same time as that used to extract EF.')
        i0 = find(tvec==t0);
        tfirst = t0;
    else
        disp('Initial time not within time domain of snapshots allotted.')
        tfirst = tvec(1,1);     
        i0 = 1;
        disp(['Integrating from t = ',num2str(tfirst)]) %Time of first snapshot
    end

    i1 = find(tvec <= Lin_Dep_Time, 1, 'last');
    t1 = tvec(i1); 

    GRt_full = dfdt(real(log(ModeVec)), tvec, 0);
    FQt_full = dfdt(imag(log(ModeVec)), tvec, 1);

    GRt = mean(GRt_full(:,:,i0:i1-1), 3, 'omitnan');
    FQt = mean(FQt_full(:,:,i0:i1-1), 3, 'omitnan');


    PowerThreshold = 0.01 * max(Power2D(:));
    ValidModesMask = Power2D > PowerThreshold; %Filter to remove modes too weak in power to be important (i.e. noise)

    GR_filtered = GRt;
    GR_filtered(~ValidModesMask) = 0; % Suppress low-power noise

    [M, I] = max(GR_filtered(:));
    [ik0,il0] = ind2sub(size(GRt),I);
%     ik0 = 130; il0 = 34;
%     M = GRt(ik0,il0);
    disp('Fastest-Growing Mode:')
    disp(['GR = ',num2str(M)])
    disp(['FQ = ',num2str(FQt(ik0,il0))])
    disp(['kx = ',num2str(kxvec(ik0))])
    disp(['ky = ',num2str(kyvec(il0))])
    fid = fopen(fullfile(SaveDirectory,'FGM.txt'),'w');
    fprintf(fid, 'GR = %f\n', (M));
    fprintf(fid, 'FQ = %f\n', (FQt(ik0,il0))); 
    fprintf(fid, 'kx = %f\n', (kxvec(ik0)));
    fprintf(fid, 'ky = %f\n', (kyvec(il0)));
    fprintf(fid, '(Marked by magenta dot on plots)');
    fclose(fid);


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

    if AutoCrop == true
        %Crop out negative gr data
        [posrow, poscol] = find(GRt > 1e-10);
        XL = [kxvec(min(posrow)), kxvec(max(posrow))];
        YL = [kyvec(min(poscol)), kyvec(max(poscol))];
    else
        % Just use the full bounds of the wavenumber arrays
        XL = [kxvec(1), kxvec(end)];
        YL = [kyvec(1), kyvec(end)];
    end
    figure
    levs = linspace(1e-10, max(GRt(:)), Cont_No);
    contourf(kxvec,kyvec,squeeze(GRt)',levs)
    hold on
    plot(kxvec(ik0),kyvec(il0),'.','MarkerSize',16.0,'Color','magenta')
    %surf(kxvec,kyvec,squeeze(GRt)')
    %view(2);
    colorbar
    colormap(CM)
    if max(GRt(:))>1e-10
        clim([1e-10,max(GRt(:))])
    else
        %No clim set as there are no upper and lower bounds or max of GR is
        %negative.
    end
    xlim(XL);
    ylim(YL);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Re(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(tfirst),', ',num2str(t1),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'GR_kx_ky')


    figure
    contourf(kxvec,kyvec,squeeze(FQt)',Cont_No)
    %surf(kxvec,kyvec,squeeze(FQt)')
    %view(2);
    hold on
    plot(kxvec(ik0),kyvec(il0),'.','MarkerSize',16.0,'Color','magenta')
    colorbar
    colormap(CM)
    if min(FQt(:))~=max(FQt(:))
        clim([min(FQt(:)),max(FQt(:))])
    else
        %No clim set as there are no upper and lower bounds
    end
    xlim(XL);
    ylim(YL);
    xlabel('$k_{x}$','Interpreter','latex')
    ylabel('$k_{y}$','Interpreter','latex')
    title('$Im(\sigma(k_{x},k_{y}))$','Interpreter','latex')
    subtitle(['$t = [$ ',num2str(tfirst),', ',num2str(t1),'$]$'],'Interpreter','latex')
    hold off
    Autosave(AS,SaveDirectory,'FQ_kx_ky')


    


    %Full EF Generation
    if EFGen == true
        disp('Producing full eigenfunctions file.')
        EFG(Var0,P,kxvec,kyvec,x,y,z,t0,ik0,il0,SaveDirectory,AS,BGFT);
    end



end


% First Partial Time Derivative
% function df_dt = dfdt(f,t,k)
%     nt = length(t);
%     df_dt = zeros(size(f));
%     
%     for i = 1:nt-1
%         if (f(:,:,i+1) - f(:,:,i)) > pi
%             df_dt(:,:,i) = (f(:,:,i+1) - f(:,:,i) - 2*pi*k)/(t(i+1) - t(i));
%         elseif (f(:,:,i+1) - f(:,:,i)) < -pi
%             df_dt(:,:,i) = (f(:,:,i+1) - f(:,:,i) + 2*pi*k)/(t(i+1) - t(i));
%         else
%             df_dt(:,:,i) = (f(:,:,i+1) - f(:,:,i))/(t(i+1) - t(i));
%         end
%     end
%     if (f(:,:,nt) - f(:,:,nt-1)) > pi
%         df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1) - 2*pi*k)/(t(nt) - t(nt-1));
%     elseif (f(:,:,nt) - f(:,:,nt-1)) < -pi
%         df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1) + 2*pi*k)/(t(nt) - t(nt-1));
%     else
%         df_dt(:,:,nt) = (f(:,:,nt) - f(:,:,nt-1))/(t(nt) - t(nt-1));
%     end    
%     
% end

function df_dt = dfdt(f, t, is_imaginary)
    % f: The log data (e.g., real(log(ModeVec)) or imag(log(ModeVec)))
    % t: Time vector
    % is_imaginary: Boolean (1 if f is the phase/imaginary part, 0 if real)

    if is_imaginary
        % Unwrap the phase along the time dimension (dim 3)
        % This prevents the 2*pi jumps from ruining the derivative
        f = unwrap(f, [], 3);
    end

    % Use gradient for a more accurate central difference derivative
    % If your t-steps are non-uniform, gradient(f, t) handles it automatically
    % Otherwise, for simple forward/backward differences:
    
    df_dt = zeros(size(f));
    dt = reshape(diff(t), 1, 1, []); % Difference in time as a 3D array
    
    % Forward difference for all steps except the last
    df_dt(:,:,1:end-1) = diff(f, 1, 3) ./ dt;
    
    % Backward difference for the final point to keep array size consistent
    df_dt(:,:,end) = (f(:,:,end) - f(:,:,end-1)) / (t(end) - t(end-1));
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