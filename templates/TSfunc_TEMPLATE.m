function [g,t,Intx,Inty,Intz,plt_name,plt_label] = TSfunc(PresetFlag,BGFT,ind,SnapsVec,DataDirectory,P,x,y,z)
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
    nx = length(x); ny = length(y); nz = length(z); %Number of grid points in each dimension

    
    
    %Preset List:
    %0 -- Custom (typical choice)
    %1.0 -- xy average of |u| over time
    %1.1 -- xy average of ux over time
    %1.2 -- xy average of uy over time
    %1.3 -- xy average of uz over time
    %2.0 -- xy average of sqrt(F)|B| over time
    %2.1 -- xy average of sqrt(F)Bx over time
    %2.2 -- xy average of sqrt(F)By over time
    %2.3 -- xy average of sqrt(F)Bz over time
    %3.0 -- Volume average of |u|^2 over time
    %3.1 -- Volume average of ux^2 over time
    %3.2 -- Volume average of uy^2 over time
    %3.3 -- Volume average of uz^2 over time
    %4.0 -- RHS 1D (custom equation)
    %4.1 -- RHS 1D momentum equation for wound up field: x component
    %4.2 -- RHS 1D momentum equation for wound up field: y component
    %4.3 -- RHS 1D momentum equation for wound up field: z component
    %5 -- xy average of specific angular momentum as a function of z and t
    %6 -- Volume average of Reynolds - Maxwell stress tensor zx component
    %7 -- Volume average of Maxwell stress tensor zx component
    %8 -- xy average of F(Bx - A0)^2 as a function of z and t
    %9 -- Amplified Fx as a function of t (assumes a horizontal field is being wound up from a vertical field)
    %10.0 -- xy average of |EMF| over time
    %10.1 -- xy average of EMF_x over time
    %10.2 -- xy average of EMF_y over time
    %10.3 -- xy average of EMF_z over time
    %11.0 to 11.3 -- Time series of power at various kx, ky and z


    PF = floor(PresetFlag); PFVar = int16((PresetFlag - PF)*10);
    if ismember(PFVar,[0,1,2,3]) == false
        disp('Incorrect value for preset flag enetered.')
        disp('Defaulting to PresetFlag = 0 (custom function).')
        PF = 0; PFVar = 0;
    end
    if (PF == 0)
        %Custom Function:
        %This is what is used when PresetFlag is 0 and hence no preset is being
        %used.
    
        g = ((Bx-A0)).^2; %4D function for time series plotting
    
    
        %Define which averaging integrals to perform: [Set to 0 or 1. At least two of
        %these flags must be on (1)]
        Intx = 1; %Average over x (0/1)
        Inty = 1; %Average over y (0/1)
        Intz = 1; %Average over z (0/1)
    
    
        %Define name and title of plot:
        plt_name = 'Av_BxPertsqrd_zt'; %Used for naming figure file
        plt_label = '$\langle \delta\!B_{x}^{2} \rangle (t)$';   %Used for labelling/ titling plot



%---------------------------------------------------------------------------------------------------------------------------
% PRESETS DEFINED BELOW. DO NOT ALTER THEM IN AN INDIVIDUAL INSTANCE OF THE CODE.
    else
        %Presets:
        switch PF
            case 1
                %Horizontally-averaged flow
                if PFVar == 0
                    %Magnitude of flow
                    g = sqrt(ux.^2 + uy.^2 + uz.^2);
                    plt_name1 = 'Abs_u';
                    plt_label1 = '$|\mathbf{u}|$';                    
                elseif PFVar == 1
                    %x component
                    g = ux;
                    plt_name1 = 'ux';
                    plt_label1 = '$u_{x}$';
                elseif PFVar == 2
                    %y component
                    g = uy;
                    plt_name1 = 'uy';
                    plt_label1 = '$u_{y}$';            
                elseif PFVar == 3
                    %z component
                    g = uz;
                    plt_name1 = 'uz';
                    plt_label1 = '$u_{z}$';
                end
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = ['HAv_',plt_name1,'_zt'];
                plt_label = ['$\langle$ ',plt_label1,' $\rangle_{xy} (z,t)$'];
            case 2
                %Horizontally-averaged field
                if PFVar == 0
                    %Magnitude of flow
                    g = sqrt(Bx.^2 + By.^2 + Bz.^2);
                    plt_name1 = 'Abs_B';
                    plt_label1 = '$|\mathbf{B}|$';                    
                elseif PFVar == 1
                    %x component
                    g = Bx;
                    plt_name1 = 'Bx';
                    plt_label1 = '$B_{x}$';
                elseif PFVar == 2
                    %y component
                    g = By;
                    plt_name1 = 'By';
                    plt_label1 = '$B_{y}$';            
                elseif PFVar == 3
                    %z component
                    g = Bz;
                    plt_name1 = 'Bz';
                    plt_label1 = '$B_{z}$';
                end
                g = sqrt(F).*g;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = ['HAv_rtF',plt_name1,'_zt'];
                plt_label = ['$\langle \sqrt{F}$ ',plt_label1,' $\rangle_{xy} (z,t)$'];
            case 3
                %Volume-averaged flow squared
                if PFVar == 0
                    %Magnitude of flow squared
                    g = (ux.^2 + uy.^2 + uz.^2);
                    plt_name1 = 'u';
                    plt_label1 = '$|\mathbf{u}|^2$';                    
                elseif PFVar == 1
                    %x component
                    g = ux.^2;
                    plt_name1 = 'ux';
                    plt_label1 = '$u^{2}_{x}$';
                elseif PFVar == 2
                    %y component
                    g = uy.^2;
                    plt_name1 = 'uy';
                    plt_label1 = '$u^{2}_{y}$';            
                elseif PFVar == 3
                    %z component
                    g = uz.^2;
                    plt_name1 = 'uz';
                    plt_label1 = '$u^{2}_{z}$';
                end
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = ['Av_',plt_name1,'sqrd_t'];
                plt_label = ['$\langle$ ',plt_label1,' $\rangle (t)$'];            
            case 4
                %Evolution Equations (For Flow or Custom) RHS
                %Note that we must not use Av as out BGFT here so we import
                %background states again assuming St growth profile (though
                %it doesn't actually matter as it is only the horizontal
                %flow and potentially thermodynamic variables that will be
                %used, not the field unless doing something custom).
                
                [U0,A0,C0,rho0,T0] = BG(P,'St',x,y,z,t,Dat);
                
                if PFVar == 0
                    VN = 'cu';
                elseif PFVar == 1
                    VN = 'ux';
                elseif PFVar == 3
                    VN = 'uz';
                end
        
                %Tags for name of plot and figure title
                if strcmp(VN,'ux'); Tag = 'dux_dt'; TTag = '$\frac{\partial u_{x}}{\partial t}(z,t)$';
                elseif strcmp(VN,'uy'); Tag = 'duy_dt'; TTag = '$\frac{\partial u_{y}}{\partial t}(z,t)$';
                elseif strcmp(VN,'uz'); Tag = 'duz_dt'; TTag = '$\frac{\partial u_{z}}{\partial t}(z,t)$';
                end
                
                %Flags (Manually change between 1 and 0 to turn individual terms on/ off)
                LF = 1; %Lorentz flag
				        if LF == 0; Tag = [Tag, '_NoLor']; TTag = [TTag, ' $- L$ ']; OnTag = [Tag,'LorOnly']; end 
                DF = 1; %Diffusion flag
				        if DF == 0; Tag = [Tag, '_NoDiff']; TTag = [TTag, ' $- D$ ']; OnTag = [Tag,'DiffOnly']; end
                AF = 1; %Advection flag
				        if AF == 0; Tag = [Tag, '_NoAdv']; TTag = [TTag, ' $- A$ ']; OnTag = [Tag,'AdvOnly']; end
                CF = 1; %Coriolis flag
                        if CF == 0; Tag = [Tag, '_NoCor']; TTag = [TTag, ' $- C$ ']; else; OnTag = [Tag,'CorOnly']; end
                SF = 1; %Stratification flag
				        if SF == 0 && strcmp(VN,'uz') == true; Tag = [Tag, '_NoStrat']; TTag = [TTag, ' $- S$ ']; end
                PF = 1; %Pressure flag
				        if PF == 0 && strcmp(VN,'uz') == true; Tag = [Tag, '_NoPress']; TTag = [TTag, ' $- P$ ']; end
                        if strcmp(VN,'uz') == false; PF = 0; SF = 0; end
                if (LF + DF + AF + CF + SF + PF) == 1
                    Tag = OnTag;
                end
		        % Lorentz terms
		        Lox = (F./rho).*Bz.*Par_z4(Bx, x, y, z);
		        Loy = (F./rho).*Bz.*Par_z4(By, x, y, z);
		        Loz = -(0.5 * F./rho).*Par_z4(Bx.^2 + By.^2, x, y, z);
        
		        % Diffusive terms
		        Dx = (Pr*kappa./rho) .* (Par_zz(ux, x, y, z) - (rho./rho0) .* Par_zz(U0, x, y, z));
		        Dy = (Pr*kappa./rho) .* Par_zz(uy, x, y, z);
		        Dz = (4/3) * (Pr*kappa./rho) .* Par_zz(uz, x, y, z);
        
		        % Advection terms
		        Ax = -uz .* Par_z4(ux, x, y, z);
		        Ay = -uz .* Par_z4(uy, x, y, z);
		        Az = -uz .* Par_z4(uz, x, y, z);
        
		        % Coriolis terms
		        Cx = -sqrt(Ta0) * Pr * kappa .* (sin(phi).*uy - cos(phi).*uz);
		        Cy =  sqrt(Ta0) * Pr * kappa .* sin(phi) .* (ux - U0);
		        Cz = -sqrt(Ta0) * Pr * kappa .* cos(phi) .* (ux - U0);
                
                      
                %Stratification and pressure terms
                Sz = theta*(m+1); Pz = -(1./rho).*Par_z4(rho.*T,x,y,z);
        
                %Full equations
                dtux = LF.*Lox + DF.*Dx + AF.*Ax + CF.*Cx;
		        dtuy = LF.*Loy + DF.*Dy + AF.*Ay + CF.*Cy;
		        dtuz = LF.*Loz + DF.*Dz + AF.*Az + CF.*Cz + SF.*Sz + PF.*Pz; %Still need to work out how best to avoid numerical noise for this
        
		        if strcmp(VN,'ux')
			        g = dtux;
		        elseif strcmp(VN,'uy')
			        g = dtuy;
		        elseif strcmp(VN,'uz')
			        g = dtuz;
                else
			        g = (F./rho).*Bz.*Par_z4(Bx,x,y,z);
			        Tag = 'Lorentz_x';
			        TTag = '$\frac{F}{\rho} B_z \frac{\partial B_x}{\partial z} (z,t)$';
                end

                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = Tag;
                plt_label = TTag;
            case 5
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
                g = L;
                Intx = 1;
                Inty = 1;
                Intz = 0;      
                plt_name = 'Av_SAM_z_t';
                plt_label = '$\langle \ell \rangle_{xy} (z,t)$';
            case 6
                %Reynolds - Maxwell Stress Tensor zx component
                g = (rho.*uz.*(ux-U0)) - (F.*(Bz - C0).*(Bx-A0)); %<T_zx> = <R_zx> - <M_zx> < 0 for outward transport of angular momentum in our system.
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_Tzx_t';
                plt_label = '$\langle T_{zx} \rangle (t)$';
            case 7
                %Maxwell Stress Tensor zx component
                g = (F.*(Bz - C0).*(Bx-A0)); 
                Intx = 1;
                Inty = 1;
                Intz = 1;
                plt_name = 'Av_Mzx_t';
                plt_label = '$\langle M_{zx} \rangle (t)$';
            case 8
                %F(BxPert^2) (space-time)
                g = F.*(Bx - A0).^2;
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = 'Av_F_BxPertsqrd_zt';
                plt_label = '$F\langle \left[B_{x} - \langle B_{x} \rangle_{xy}\right]^{2} \rangle_{xy} (z,t)$';
            case 9
                %Amplified Fx (time)
                g = F.*(max(A0(:).^2).*ones(size(A0))); %New
                %g = (max(F.*Bx(:).^2).*ones(size(Bx))); %Old
                Intx = 1;
                Inty = 1;
                Intz = 1;
                %New:
                plt_name = 'Amplified_Fx';
                plt_label = '$F_{x} = F \max(\langle B_{x} \rangle_{xy}^2) (t)$';
                %Old:
                %plt_name = 'Amplified_Fx';
                %plt_label = '$F_{x} = \max(F B^{2}_{x}) (t)$';
            case 10
                %Horizontally-averaged EMF
                [Ex,Ey,Ez] = Calc.crss(ux-U0,uy,uz,Bx-A0,By,Bz-C0);
                if PFVar == 0
                    %Magnitude of EMF
                    g = sqrt(Ex.^2 + Ey.^2 + Ez.^2);
                    plt_name1 = 'Abs_EMF';
                    plt_label1 = '$|\boldsymbol{\mathcal{E}}|$';                    
                elseif PFVar == 1
                    %x component
                    g = Ex;
                    plt_name1 = 'EMFx';
                    plt_label1 = '$\mathcal{E}_{x}$';
                elseif PFVar == 2
                    %y component
                    g = Ey;
                    plt_name1 = 'EMFy';
                    plt_label1 = '$\mathcal{E}_{y}$';           
                elseif PFVar == 3
                    %z component
                    g = Ez;
                    plt_name1 = 'EMFz';
                    plt_label1 = '$\mathcal{E}_{z}$';
                end
                Intx = 1;
                Inty = 1;
                Intz = 0;
                plt_name = ['HAv_',plt_name1,'_zt'];
                plt_label = ['$\langle$ ',plt_label1,' $\rangle_{xy} (z,t)$'];
            case 11
                %Power Time Series

                %Change kx, ky and zVal manually. Also change whether we
                %integrate over z instead.
                AvOverz = false; %If true, then it averages over z. Otherwise, it sets z to be the value defined by zVal.
                if PFVar == 0
	                kx = pi; ky = 12*pi; 
                    zVal = 0.5; %Applies only when not averaging over z.
                elseif PFVar == 1
	                kx = pi; ky = 16*pi;
                    zVal = 0.5; %Applies only when not averaging over z.
                elseif PFVar == 2
	                kx = pi; ky = 20*pi;
                    zVal = 0.5; %Applies only when not averaging over z.
                elseif PFVar == 3
                    kx = 0; ky = 12*pi;
                    zVal = 0.5; %Applies only when not averaging over z.
                end
                [X,Y] = ndgrid(x,y);
                diff = abs(zVal - z); %Find differences between the desired value and each value in the array
                [~,zidx] = min(diff);

                ft = uz.*exp(-1i.*(kx.*X + ky.*Y));
                
                if AvOverz == true            
                    g = (abs(squeeze(sum(sum(mean(ft,1),2),3))).^2).*ones(nx,ny,nz);
                    plt_name = ['Avz_Power_t_',num2str(PFVar)]; 
                    plt_label = ['$|\mathcal{F}\left[\langle u_{z} \rangle_{z}\right]|^{2}$ at $k_{x} = ',num2str(kx/pi),'\pi$, $k_{y} = ',num2str(ky/pi),'\pi$'];
                else
                    g = (abs(squeeze(sum(sum(ft(:,:,zidx),1),2))).^2).*ones(nx,ny,nz);
                    if round(zVal,2) < 1
                        dectags = ['0_',num2str(100*round(zVal,2))];
                    else
                        dectags = '1_00';
                    end
                    plt_name = ['Power_t_',num2str(PFVar),'_z',dectags]; 
                    plt_label = ['$|\mathcal{F}\left[ u_{z} \right]|^{2}$ at $z = ',num2str(z(zidx)),'$, $k_{x} = ',num2str(kx/pi),'\pi$, $k_{y} = ',num2str(ky/pi),'\pi$'];

                end
            
                Intx = 1;
                Inty = 1;
                Intz = 1;
            

        end
    end
           
end