%% EF Extraction Function
function EMF_Ex(DataDirectory,SaveDirectory0,EFSnapNo,SnapsVec,AS,CN,Flag,P,BGFT)
    
    import Calc.* %Import calculus package

    Summ = fullfile(DataDirectory,'summary.nc'); %Summary file
    if  EFSnapNo < 10
        Dat = fullfile(DataDirectory,['T16_00',num2str(EFSnapNo),'.nc']);
    elseif EFSnapNo < 100
        Dat = fullfile(DataDirectory,['T16_0',num2str(EFSnapNo),'.nc']);
    else
        Dat = fullfile(DataDirectory,['T16_',num2str(EFSnapNo),'.nc']);
    end
    
    %AS = 1; %Autosave: 1 -- On, 0 -- Off. Turns automatic saving of figures on or off. 
    SaveDirectory = fullfile(SaveDirectory0,'EMF Extraction');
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
    
    
    %Get background quantities
    [U0,A0,C0,rho0,T0] = BG(P,BGFT,x,y,z,ncread(Dat,'time'),Dat);

    
        

    %Begin Time Stepping
    NSNAPS = length(SnapsVec);
    
    if Flag == 1    %EMF(z,t)
        Ex = zeros(nz,NSNAPS);
        Ey = zeros(nz,NSNAPS);
        Ez = zeros(nz,NSNAPS);
        
        t = squeeze(zeros(1,NSNAPS));
        
        j = 1;
        for i = SnapsVec
            if i < 10
                Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
            elseif i < 100
                Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
            else
                Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
            end 
        
            
            %Import Variables:
            Bx = ncread(Dat,'Bx'); %x field
            By = ncread(Dat,'By'); %y field
            Bz = ncread(Dat,'Bz'); %z field
            ux = ncread(Dat,'U'); %x flow
            uy = ncread(Dat,'V'); %y flow
            uz = ncread(Dat,'W'); %z flow
            %T = ncread(Dat,'T'); %Temperature
            %rho = ncread(Dat,'R'); %Density
    
            %Define Perturbations to ux, Bx and Bz:
            u = ux - U0;
            a = Bx - A0;    
            c = Bz - C0;

            %Define components of e = u x B to be integrated:
            ex = uy.*c - uz.*By;
            ey = uz.*a - u.*c;
            ez = u.*By - uy.*a;
            
            for k = 1:nz
                Ex(k,j) = XYInt(ex(:,:,k),x,y)./(xmax*ymax);
                Ey(k,j) = XYInt(ey(:,:,k),x,y)./(xmax*ymax);
                Ez(k,j) = XYInt(ez(:,:,k),x,y)./(xmax*ymax);
            end
          
            t(j) = ncread(Dat,'time');
        
            j = j+1;
        end
        
        
    
      %Plot Ex(z,t):
      D = Ex;
      figure
      contourf(t,z,D,CN)
      %surf(t,z,D)
      colorbar
      colormap("jet")
      %zlim([min(D(:)),max(D(:))])
      clim([min(D(:)),max(D(:))])
      xlabel('$t$','Interpreter','latex')
      ylabel('$z$','Interpreter','latex')
      title('$\varepsilon_{x}$','Interpreter','latex')
      pbaspect([2,1,1])
      Autosave(AS,SaveDirectory,'EMF_x(z,t)')
    
      %Plot Ey(z,t):
      D = Ey;
      figure
      contourf(t,z,D,CN)
      %surf(t,z,D)
      colorbar
      colormap("jet")
      %zlim([min(D(:)),max(D(:))])
      clim([min(D(:)),max(D(:))])
      xlabel('$t$','Interpreter','latex')
      ylabel('$z$','Interpreter','latex')
      title('$\varepsilon_{y}$','Interpreter','latex')
      pbaspect([2,1,1])
      Autosave(AS,SaveDirectory,'EMF_y(z,t)')
    
    
      %Plot Ez(z,t):
      D = Ez;
      figure
      contourf(t,z,D,CN)
      %surf(t,z,D)
      colorbar
      colormap("jet")
      %zlim([min(D(:)),max(D(:))])
      clim([min(D(:)),max(D(:))])
      xlabel('$t$','Interpreter','latex')
      ylabel('$z$','Interpreter','latex')
      title('$\varepsilon_{z}$','Interpreter','latex')
      pbaspect([2,1,1])
      Autosave(AS,SaveDirectory,'EMF_z(z,t)(z,t)')
    
    else    %EMF(t)
    
        Ex = zeros(1,NSNAPS);
        Ey = zeros(1,NSNAPS);
        Ez = zeros(1,NSNAPS);
        
        t = squeeze(zeros(1,NSNAPS));
        
        j = 1;
        for i = SnapsVec
            if i < 10
                Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
            elseif i < 100
                Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
            else
                Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
            end 
        
            
            %Import Variables:
            Bx = ncread(Dat,'Bx'); %x field
            By = ncread(Dat,'By'); %y field
            Bz = ncread(Dat,'Bz'); %z field
            ux = ncread(Dat,'U'); %x flow
            uy = ncread(Dat,'V'); %y flow
            uz = ncread(Dat,'W'); %z flow
            %T = ncread(Dat,'T'); %Temperature
            %rho = ncread(Dat,'R'); %Density
    
            %Define Perturbations to ux and Bx:
            u = ux - U0;
            a = Bx - A0;    
            c = Bz - C0;

            %Define components of e = u x B to be integrated:
            ex = uy.*c - uz.*By;
            ey = uz.*a - u.*c;
            ez = u.*By - uy.*a;
            
            
            Ex(j) = MVInt(ex,x,y,z)./(xmax*ymax*zmax);
            Ey(j) = MVInt(ey,x,y,z)./(xmax*ymax*zmax);
            Ez(j) = MVInt(ez,x,y,z)./(xmax*ymax*zmax);
            
          
            t(j) = ncread(Dat,'time');
        
            j = j+1;
        end
        
        
    
      %Plot Ex(t):
      D = squeeze(Ex);
      figure
      plot(t,D)
      xlabel('$t$','Interpreter','latex')
      ylabel('$\varepsilon_{x}$','Interpreter','latex')
      Autosave(AS,SaveDirectory,'EMF_x(t)')
    
      %Plot Ey(t):
      D = squeeze(Ey);
      figure
      plot(t,D)
      xlabel('$t$','Interpreter','latex')
      ylabel('$\varepsilon_{y}$','Interpreter','latex')
      Autosave(AS,SaveDirectory,'EMF_y(t)')
    
    
      %Plot Ez(t):
      D = squeeze(Ez);
      figure
      plot(t,D)
      xlabel('$t$','Interpreter','latex')
      ylabel('$\varepsilon_{z}$','Interpreter','latex')
      Autosave(AS,SaveDirectory,'EMF_z(t)')
    
    
      %Time-averaged EMF Magnitude:
      t0 = t(1);
      t1 = t(end-1);
      Mod_EMF = sqrt(Ex.^2 + Ey.^2 + Ez.^2);
      Av_EMF = TimeAv(Mod_EMF,t,t0,t1);

      msg = ['Time-averaged |EMF| = ', num2str(Av_EMF)];
      disp(msg);
    
      outfile = fullfile(SaveDirectory, 'EMF_Av.txt');
      fid = fopen(outfile, 'w');
      if fid ~= -1
         fprintf(fid, '%s\n', msg);
         fclose(fid);
      else
         warning('Could not open file %s for writing.', outfile);
      end
    end  
end

