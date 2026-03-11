function [g,t,Intx,Inty,Intz,plt_name,plt_label] = TSfunc(BGFT,ind,SnapsVec,DataDirectory,P,x,y,z)
    %THIS IS THE FUNCTION WHICH WE PRODUCE A TIME SERIES FROM. IT IS A 3D
    %FUNCTION DEFINED AT EACH SNAPSHOT, AND INTEGRALS IN THE MAIN TIME
    %STEPPING SEQUENCE WILL TAKE CARE OF THE SPATIAL DEPENDENCE AS
    %SPECIFIED BY THE CORRECT CHOICES OF INTEGRAL FLAGS.
    
    import Calc.* %Import calculus package
    
    i = SnapsVec(ind);
    if i < 10
        Dat = fullfile(DataDirectory,['T16_00',num2str(i),'.nc']);
    elseif i < 100
        Dat = fullfile(DataDirectory,['T16_0',num2str(i),'.nc']);
    else
        Dat = fullfile(DataDirectory,['T16_',num2str(i),'.nc']);
    end 

    %Import Parameters
    kappa = P.kappa; F = P.F; m = P.m; gamma = P.gamma; 
    Pr = P.Pr; zeta = P.zeta; Ta0 = P.Ta0; theta = P.theta;
    phi = P.phi; S = P.S; Ra = P.Ra; Q = P.Q; b = P.b;
    
    
    %Import Variables:
    Bx = ncread(Dat,'Bx'); %x field
    By = ncread(Dat,'By'); %y field
    Bz = ncread(Dat,'Bz'); %z field
    ux = ncread(Dat,'U'); %x flow
    uy = ncread(Dat,'V'); %y flow
    uz = ncread(Dat,'W'); %z flow
    T = ncread(Dat,'T'); %Temperature
    rho = ncread(Dat,'R'); %Density

    t = ncread(Dat,'time'); %Time of snapshot

    %Background State Functions
    [U0,A0,C0,rho0,T0] = BG(P,BGFT,x,y,z,t,Dat);

    dx = x(2) - x(1);
    dy = y(2) - y(1);
    Lx = max(x)+dx;    %Length of x domain
    Ly = max(y)+dy;    %Length of y domain
    Lz = max(z);    %Length of x domain

    
    %*********[MANUALLY CHANGE]*********
    PresetFlag = 0; %Flag for preset choices (change manually; default value 0). [0 -- Use custom quantity (i.e. no preset). All numbers above 0 correspond to the preset numbers defined below]
    %***********************************
                %Preset List:
                %0 -- Custom (typical choice)
                %1 -- Volume average of magnetic tension (magnitude squared) over time
                %2 -- Volume average of magnetic pressure (magnitude squared) over time
                %3 -- Volume average of uz^2 over time
                %4 -- xy average of sqrt(F)Bx as a function of z and t
                %5 -- xy average of sqrt(F)By as a function of z and t
                %6 -- xy average of specific angular momentum as a function of z and t
                %7 -- Volume average of Reynolds - Maxwell stress tensor zx component
                %8 -- Volume average of Maxwell stress tensor zx component
                %9 -- xy average of F(Bx - A0)^2 as a function of z and t
                %10 -- xy average of (uz)^2 as a function of z and t



    PF = PresetFlag;
    if (PF == 0)
        %Custom Function:
        %This is what is used when PresetFlag is 0 and hence no preset is being
        %used.
    
        g = sqrt(F).*Bx; %4D function for time series plotting
    
    
        %Define which averaging integrals to perform: [Set to 0 or 1. At least two of
        %these flags must be on (1)]
        Intx = 1; %Average over x (0/1)
        Inty = 1; %Average over y (0/1)
        Intz = 0; %Average over z (0/1)
    
    
        %Define name and title of plot:
        plt_name = 'Av_rtFBx_zt'; %Used for naming figure file
        plt_label = '$\sqrt{F}\langle B_{x} \rangle_{xy} (z,t)$';   %Used for labelling/ titling plot



%---------------------------------------------------------------------------------------------------------------------------
% PRESETS DEFINED BELOW. DO NOT ALTER THEM IN AN INDIVIDUAL INSTANCE OF THE CODE.
    else
        %Presets:
        switch PF
            case 1
        	    %Magnetic Tension (time)
                ft = zeros(length(x),length(y),length(z),3);
                B = zeros(length(x),length(y),length(z),3);
                B(:,:,:,1) = Bx;
                B(:,:,:,2) = By;
                B(:,:,:,3) = Bz;
                for i = 1:3
		            f = squeeze(B(:,:,:,i));
		            ft(:,:,:,i) = F.*(Bx.*Par_x4(f,x,y,z) + By.*Par_y4(f,x,y,z) + Bz.*Par_z4(f,x,y,z));
                end
	            mod_ft2 = squeeze((ft(:,:,:,1).^2 + ft(:,:,:,2).^2 + ft(:,:,:,3).^2));
                g = mod_ft2;
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_MagTen_t';
                plt_label = '$\langle |F \left(\mathbf{B}\cdot\nabla\right)\mathbf{B}|^{2} \rangle (t)$'; 
            
            case 2
                %Magnetic Pressure (time)
                fp = zeros(length(x),length(y),length(z),3);
                f = F.*(Bx.^2 + By.^2 + Bz.^2);
                fp(:,:,:,1) = Par_x4(f,x,y,z);
                fp(:,:,:,2) = Par_y4(f,x,y,z);
                fp(:,:,:,3) = Par_z4(f,x,y,z);
                mod_fp2 = squeeze((fp(:,:,:,1).^2 + fp(:,:,:,2).^2 + fp(:,:,:,3).^2));
                g = mod_fp2;
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_MagPress_t';
                plt_label = '$\langle |\nabla \left(F B^{2}\right)|^{2} \rangle (t)$';

            case 3
                %uz^2 (time)
                g = uz.^2;
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_uzsqrd_t';
                plt_label = '$\langle u_{z}^{2} \rangle (t)$';

            case 4
                %sqrt(F)Bx (space-time)
                g = sqrt(F).*Bx;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = 'Av_rtFBx_zt';
                plt_label = '$\sqrt{F}\langle B_{x} \rangle_{xy} (z,t)$';

            case 5
                %sqrt(F)By (space-time)
                g = sqrt(F).*By;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = 'Av_rtFBy_zt';
                plt_label = '$\sqrt{F}\langle B_{y} \rangle_{xy} (z,t)$';
            
            case 6
                %Specific angular momentum (space-time)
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
            
            
                %Define which averaging integrals to perform: [Set to 0 or 1. At least two of
                %these flags must be on (1)]
                Intx = 1; %Average over x (0/1)
                Inty = 1; %Average over y (0/1)
                Intz = 0; %Average over z (0/1)
            
            
                %Define name and title of plot:
                plt_name = 'Av_SAM_z_t'; %Used for naming figure file
                plt_label = '$\langle \ell \rangle_{xy} (z,t)$';   %Used for labelling/ titling plot

            case 7
                %Reynolds - Maxwell Stress Tensor zx component
                g = (rho.*uz.*(ux-U0)) - (F.*(Bz - C0).*(Bx-A0)); %<T_zx> = <R_zx> - <M_zx> < 0 for outward transport of angular momentum in our system.
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_Tzx_t';
                plt_label = '$\langle T_{zx} \rangle (t)$';
            case 8
                %Maxwell Stress Tensor zx component
                g = (F.*(Bz - C0).*(Bx-A0)); 
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_Mzx_t';
                plt_label = '$\langle M_{zx} \rangle (t)$';
            case 9
                %F(BxPert^2) (space-time)
                g = F.*(Bx - A0).^2;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = 'Av_F_BxPertsqrd_zt';
                plt_label = '$F\langle \left[B_{x} - \langle B_{x} \rangle_{xy}\right]^{2} \rangle_{xy} (z,t)$';
            case 10
                %(uz^2) (space-time)
                g = uz.^2;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = 'Av_uzsqrd_zt';
                plt_label = '$\langle u^{2}_{z} \rangle_{xy} (z,t)$';
        end
    end

           
end