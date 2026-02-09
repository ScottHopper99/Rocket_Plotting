%%% THIS FILE CONTAINS FUNCTIONS FOR CALCULUS (I.E. DERIVATIVES AND
%%% INTEGRALS)
classdef Calc
    methods (Static)
    %-----------------
        %% Derivatives:
        % First Spatial Derivatives
        function dfdx = Par_x(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdx = zeros(size(f));
            
            dx = x(2) - x(1); %dx defined such that x0 and xNx are the same point for periodicity
        
            for iz = 1:nz
                for iy = 1:ny
                    for ix = 1:nx-1
                        dfdx(ix,iy,iz) = (f(ix+1,iy,iz) - f(ix,iy,iz))./dx;
                    end
                    dfdx(nx,iy,iz) = (f(nx,iy,iz) - f(nx-1,iy,iz))./dx;
                end
            end    
        end
        
        function dfdy = Par_y(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdy = zeros(size(f));
            
            dy = y(2) - y(1); %dy defined such that y0 and yNy are the same point for periodicity
        
            for iz = 1:nz
                for ix = 1:nx
                    for iy = 1:ny-1
                        dfdy(ix,iy,iz) = (f(ix,iy+1,iz) - f(ix,iy,iz))./dy;
                    end
                    dfdy(ix,ny,iz) = (f(ix,ny,iz) - f(ix,ny-1,iz))./dy;
                end
            end    
        end
        
        function dfdz = Par_z(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdz = zeros(size(f));
            
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
        
            for iy = 1:ny
                for ix = 1:nx
                    for iz = 1:nz-1
                        dfdz(ix,iy,iz) = (f(ix,iy,iz+1) - f(ix,iy,iz))./dz;
                    end
                    dfdz(ix,iy,nz) = (f(ix,iy,nz) - f(ix,iy,nz-1))./dz;
                end
            end    
        end
        
        % Second Spatial Derivatives
        function d2fdx = Par_xx(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            d2fdx = zeros(size(f));
            
            dx = x(2) - x(1); %dx defined such that x0 and xNx are the same point for periodicity
        
            for iz = 1:nz
                for iy = 1:ny
                    d2fdx(1,iy,iz) = (f(3,iy,iz) - 2.*f(2,iy,iz) + f(1,iy,iz))./(dx^2);
                    for ix = 2:nx-1
                        d2fdx(ix,iy,iz) = (f(ix+1,iy,iz) - 2.*f(ix,iy,iz) + f(ix-1,iy,iz))./(dx^2);
                    end
                    d2fdx(nx,iy,iz) = (f(nx,iy,iz) - 2.*f(nx-1,iy,iz) + f(nx-2,iy,iz))./(dx^2);
                end
            end    
        end
        
        function d2fdy = Par_yy(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            d2fdy = zeros(size(f));
            
            dy = y(2) - y(1); %dy defined such that y0 and yNy are the same point for periodicity
        
            for iz = 1:nz
                for ix = 1:nx
                    d2fdy(ix,1,iz) = (f(ix,3,iz) - 2.*f(ix,2,iz) + f(ix,1,iz))./(dy^2);
                    for iy = 2:ny-1
                        d2fdy(ix,iy,iz) = (f(ix,iy+1,iz) - 2.*f(ix,iy,iz) + f(ix,iy-1,iz))./(dy^2);
                    end
                    d2fdy(ix,ny,iz) = (f(ix,ny,iz) - 2.*f(ix,ny-1,iz) + f(ix,ny-2,iz))./(dy^2);
                end
            end    
        end
        
        function d2fdz = Par_zz(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            d2fdz = zeros(size(f));
            
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
        
            for iy = 1:ny
                for ix = 1:nx
                    d2fdz(ix,iy,1) = (f(ix,iy,3) - 2.*f(ix,iy,2) + f(ix,iy,1))./(dz^2);
                    for iz = 2:nz-1
                        d2fdz(ix,iy,iz) = (f(ix,iy,iz+1) - 2.*f(ix,iy,iz) + f(ix,iy,iz-1))./(dz^2);
                    end
                    d2fdz(ix,iy,nz) = (f(ix,iy,nz) - 2.*f(ix,iy,nz-1) + f(ix,iy,nz-2))./(dz^2);
                end
            end    
        end
        
        % 4th Order First Spatial Derivatives (Using Central Finite Difference)
            %(We assume periodic BCs in x and y here, where we didn't above.)
        function dfdx = Par_x4(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdx = zeros(size(f));
            
            dx = x(2) - x(1);
        
            for iz = 1:nz
                for iy = 1:ny
                    % 4th-order centered differences in interior
                    for ix = 3:nx-2
                        dfdx(ix,iy,iz) = (-(1/12)*f(ix+2,iy,iz) + (2/3)*f(ix+1,iy,iz) - (2/3)*f(ix-1,iy,iz) + (1/12)*f(ix-2,iy,iz))/dx;
                    end
                    
                    % Handle periodic boundaries with wrapping
                    % ix = 1
                    dfdx(1,iy,iz) = (-(1/12)*f(3,iy,iz) + (2/3)*f(2,iy,iz) - (2/3)*f(nx,iy,iz) + (1/12)*f(nx-1,iy,iz))/dx;
                    % ix = 2
                    dfdx(2,iy,iz) = (-(1/12)*f(4,iy,iz) + (2/3)*f(3,iy,iz) - (2/3)*f(1,iy,iz) + (1/12)*f(nx,iy,iz))/dx;
                    % ix = nx-1
                    dfdx(nx-1,iy,iz) = (-(1/12)*f(1,iy,iz) + (2/3)*f(nx,iy,iz) - (2/3)*f(nx-2,iy,iz) + (1/12)*f(nx-3,iy,iz))/dx;
                    % ix = nx
                    dfdx(nx,iy,iz) = (-(1/12)*f(2,iy,iz) + (2/3)*f(1,iy,iz) - (2/3)*f(nx-1,iy,iz) + (1/12)*f(nx-2,iy,iz))/dx;
                end
            end    
        end
        
        function dfdy = Par_y4(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdy = zeros(size(f));
            
            dy = y(2) - y(1);
        
            for iz = 1:nz
                for ix = 1:nx
                    % 4th-order centered differences in interior
                    for iy = 3:ny-2
                        dfdy(ix,iy,iz) = (-(1/12)*f(ix,iy+2,iz) + (2/3)*f(ix,iy+1,iz) - (2/3)*f(ix,iy-1,iz) + (1/12)*f(ix,iy-2,iz))/dy;
                    end
                    
                    % Handle periodic boundaries with wrapping
                    % iy = 1
                    dfdy(ix,1,iz) = (-(1/12)*f(ix,3,iz) + (2/3)*f(ix,2,iz) - (2/3)*f(ix,ny,iz) + (1/12)*f(ix,ny-1,iz))/dy;
                    % iy = 2
                    dfdy(ix,2,iz) = (-(1/12)*f(ix,4,iz) + (2/3)*f(ix,3,iz) - (2/3)*f(ix,1,iz) + (1/12)*f(ix,ny,iz))/dy;
                    % iy = ny-1
                    dfdy(ix,ny-1,iz) = (-(1/12)*f(ix,1,iz) + (2/3)*f(ix,ny,iz) - (2/3)*f(ix,ny-2,iz) + (1/12)*f(ix,ny-3,iz))/dy;
                    % iy = ny
                    dfdy(ix,ny,iz) = (-(1/12)*f(ix,2,iz) + (2/3)*f(ix,1,iz) - (2/3)*f(ix,ny-1,iz) + (1/12)*f(ix,ny-2,iz))/dy;
                end
            end    
        end
        function dfdz = Par_z4(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
        
            dfdz = zeros(size(f));
            
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
        
            for iy = 1:ny
                for ix = 1:nx
                    for iz = 3:nz-2
                        dfdz(ix,iy,iz) = (-(1/12).*f(ix,iy,iz+2) + (2/3).*f(ix,iy,iz+1) - (2/3).*f(ix,iy,iz-1) + (1/12).*f(ix,iy,iz-2))./(dz);
                    end
                    %Use 3rd order forward difference for first 2 points
                    dfdz(ix,iy,1) = ((1/3).*f(ix,iy,4) - (3/2).*f(ix,iy,3) + 3.*f(ix,iy,2) - (11/6).*f(ix,iy,1))./(dz);
                    dfdz(ix,iy,2) = ((1/3).*f(ix,iy,5) - (3/2).*f(ix,iy,4) + 3.*f(ix,iy,3) - (11/6).*f(ix,iy,2))./(dz);
                    %Use 3rd order backward difference for last 2 points
                    dfdz(ix,iy,nz-1) = ((-1/3).*f(ix,iy,nz-4) + (3/2).*f(ix,iy,nz-3) - 3.*f(ix,iy,nz-2) + (11/6).*f(ix,iy,nz-1))./(dz);
                    dfdz(ix,iy,nz) = ((-1/3).*f(ix,iy,nz-3) + (3/2).*f(ix,iy,nz-2) - 3.*f(ix,iy,nz-1) + (11/6).*f(ix,iy,nz))./(dz);
                end
            end    
        end
        
        % First Partial Time Derivative
        function df_dt = dt(f,t,k)
            nt = length(t);
            df_dt = zeros(1,nt);
        
            %k = 0; %0 or 1 -- Turning phase shifting for log of complex number off or on
            
            for i = 1:nt-1
                if (f(i+1) - f(i)) > pi
                    df_dt(1,i) = (f(i+1) - f(i) - 2*pi*k)/(t(i+1) - t(i));
                elseif (f(i+1) - f(i)) < -pi
                    df_dt(1,i) = (f(i+1) - f(i) + 2*pi*k)/(t(i+1) - t(i));
                else
                    df_dt(1,i) = (f(i+1) - f(i))/(t(i+1) - t(i));
                end
            end
            if (f(nt) - f(nt-1)) > pi
                df_dt(1,nt) = (f(nt) - f(nt-1) - 2*pi*k)/(t(nt) - t(nt-1));
            elseif (f(nt) - f(nt-1)) < -pi
                df_dt(1,nt) = (f(nt) - f(nt-1) + 2*pi*k)/(t(nt) - t(nt-1));
            else
                df_dt(1,nt) = (f(nt) - f(nt-1))/(t(nt) - t(nt-1));
            end    
            
        end
        
        %Spectral Partial Derivatives for x and y
        function df = SpecPar_x(f,x,y,z)
        nx = length(x);
        ny = length(y);
        nz = length(z);
        dx = x(2) - x(1);
        dy = y(2) - y(1);
        dz = z(2) - z(1);
        Lx = max(x) + dx;
        Ly = max(y) + dy;
        Lz = max(z);
        
        df = zeros(nx,ny,nz); %Derivative array
        
        %Derivative-Specific Quantities:
        L = Lx;
        N = nx;
        ni = ny;
        nj = nz;
        
        k = [0:N/2-1, -N/2:-1].*(2*pi/L); %Wavenumber vector
        
        
        
        for i = 1:ni
            for j = 1:nj
                g = squeeze(f(:,i,j))'; %Transposed so that it has the same dimensions as k
                F = fft(g);    %Fourier transform
                df(:,i,j) = real(ifft((1j.*k.*F)));   %Multiply by ik and inverse Fourier transform to get derivative
            end
        end
        end
        
        
        function d2f = SpecPar_xx(f,x,y,z)
        nx = length(x);
        ny = length(y);
        nz = length(z);
        dx = x(2) - x(1);
        dy = y(2) - y(1);
        dz = z(2) - z(1);
        Lx = max(x) + dx;
        Ly = max(y) + dy;
        Lz = max(z);
        
        d2f = zeros(nx,ny,nz); %Derivative array
        
        %Derivative-Specific Quantities:
        L = Lx;
        N = nx;
        ni = ny;
        nj = nz;
        
        k = [0:N/2-1, -N/2:-1].*(2*pi/L); %Wavenumber vector
        
        
        
        for i = 1:ni
            for j = 1:nj
                g = squeeze(f(:,i,j))'; %Transposed so that it has the same dimensions as k
                F = fft(g);    %Fourier transform
                d2f(:,i,j) = real(ifft((1j.*k.*1j.*k.*F)));   %Multiply by (ik)^2 and inverse Fourier transform to get derivative
            end
        end
        end
        
        
        function df = SpecPar_y(f,x,y,z)
        nx = length(x);
        ny = length(y);
        nz = length(z);
        dx = x(2) - x(1);
        dy = y(2) - y(1);
        dz = z(2) - z(1);
        Lx = max(x) + dx;
        Ly = max(y) + dy;
        Lz = max(z);
        
        df = zeros(nx,ny,nz); %Derivative array
        
        %Derivative-Specific Quantities:
        L = Ly;
        N = ny;
        ni = nx;
        nj = nz;
        
        k = [0:N/2-1, -N/2:-1].*(2*pi/L); %Wavenumber vector
        
        
        
        for i = 1:ni
            for j = 1:nj
                g = squeeze(f(i,:,j));
                F = fft(g);    %Fourier transform
                df(i,:,j) = real(ifft((1j.*k.*F)));   %Multiply by ik and inverse Fourier transform to get derivative
            end
        end
        end
        
        
        function d2f = SpecPar_yy(f,x,y,z)
        nx = length(x);
        ny = length(y);
        nz = length(z);
        dx = x(2) - x(1);
        dy = y(2) - y(1);
        dz = z(2) - z(1);
        Lx = max(x) + dx;
        Ly = max(y) + dy;
        Lz = max(z);
        
        d2f = zeros(nx,ny,nz); %Derivative array
        
        %Derivative-Specific Quantities:
        L = Ly;
        N = ny;
        ni = nx;
        nj = nz;
        
        k = [0:N/2-1, -N/2:-1].*(2*pi/L); %Wavenumber vector
        
        
        
        for i = 1:ni
            for j = 1:nj
                g = squeeze(f(i,:,j));
                F = fft(g);    %Fourier transform
                d2f(i,:,j) = real(ifft((1j.*k.*1j.*k.*F)));   %Multiply by (ik)^2 and inverse Fourier transform to get derivative
            end
        end
        end

        %% Integrals
        % 1D Trapezium Rule -- z
        function Iz = ZInt(f,z)
            nz = length(z);
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
            
            Iz = 0;
            for k = 1:nz
                if k == 1 || k == nz
                    Iz = Iz + f(k)*dz/2;
                else
                    Iz = Iz + f(k)*dz;
                end
            end
        end

        % 1D Trapezium Rule for Multivariate Functions -- z
        function Iz = ZInt_fxyz(f,x,y,z)
            nz = length(z);
            nx = length(x); ny = length(y);
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
            I = zeros(nx,ny);
            for i = 1:nx
                for j = 1:ny
                    for k = 1:nz
                        if k == 1 || k == nz
                            I(i,j) = I(i,j) + squeeze(f(i,j,k))*dz/2;
                        else
                            I(i,j) = I(i,j) + squeeze(f(i,j,k))*dz;
                        end
                    end
                end
            end
            Iz = I;
        end

        % 1D Trapezium Rule for Multivariate Functions -- x
        function Ix = XInt_fxyz(f,x,y,z)
            nz = length(z);
            nx = length(x); ny = length(y);
            dx = (x(2)-x(1)); %dx defined such that x0 and xNx are the same point (i.e. periodic BCs)
            I = zeros(ny,nz);
            for i = 1:ny
                for j = 1:nz
                    for k = 1:nx
                        I(i,j) = I(i,j) + squeeze(f(k,i,j))*dx;
                    end
                end
            end
            Ix = I;
        end

        % 1D Trapezium Rule for Multivariate Functions -- y
        function Iy = YInt_fxyz(f,x,y,z)
            nz = length(z);
            nx = length(x); ny = length(y);
            dy = (y(2)-y(1)); %dy defined such that y0 and yNy are the same point (i.e. periodic BCs)
            I = zeros(nx,nz);
            for i = 1:nx
                for j = 1:nz
                    for k = 1:ny
                        I(i,j) = I(i,j) + squeeze(f(i,k,j))*dy;
                    end
                end
            end
            Iy = I;
        end

        % 2D Trapezium Rule -- x and y
        function Ixy = XYInt(f,x,y)
            nx = length(x);
            ny = length(y);
            
            dx = x(2) - x(1); %dx defined such that x0 and xNx are the same point for periodicity
            dy = y(2) - y(1); %dy defined such that y0 and yNy are the same point for periodicity
            
        
            Ixy = 0;
            for j = 1:ny
                Ix = 0;
                for i = 1:nx
                    Ix = Ix + f(i,j)*dx; %Integrate over x
                end
                Ixy = Ixy + Ix*dy; %Integrate over y
            end
        end



        % 3D Trapezium Rule
        function Ixyz = MVInt(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
            
            %dx = (x(end))/(nx); %dx defined such that x0 and xNx are the same point for periodicity
            %dy = (y(end))/(ny); %dy defined such that y0 and yNy are the same point for periodicity
            dx = x(2) - x(1);
            dy = y(2) - y(1);
            
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
            
            Ixyz = 0;
            for k = 1:nz
                Ixy = 0;
                for j = 1:ny
                    Ix = 0;
                    for i = 1:nx
                        Ix = Ix + f(i,j,k)*dx; %Integrate over x
                    end
                    Ixy = Ixy + Ix*dy; %Integrate over y
                end
                if k == 1 || k == nz
                    Ixyz = Ixyz + Ixy*dz/2; %Integrate over z at the boundaries
                else
                    Ixyz = Ixyz + Ixy*dz; %Integrate over z over the rest of the domain
                end
            end
        end


        % Integrate f(x,y,z) over x and y
        function Ixy = XYInt_fxyz(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
            
            dx = x(2) - x(1); %dx defined such that x0 and xNx are the same point for periodicity
            dy = y(2) - y(1); %dy defined such that y0 and yNy are the same point for periodicity
            
        
            Ixy = zeros(1,nz);
            for k = 1:nz
                for j = 1:ny
                    Ix = 0;
                    for i = 1:nx
                        Ix = Ix + f(i,j,k)*dx; %Integrate over x
                    end
                    Ixy(k) = Ixy(k) + Ix*dy; %Integrate over y
                end
            end
        end

        % Integrate f(x,y,z) over x and z
        function Ixz = XZInt_fxyz(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
            
            dx = x(2) - x(1); %dx defined such that x0 and xNx are the same point for periodicity
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
            
        
            Ixz = zeros(1,ny);
            for k = 1:ny
                for j = 1:nz
                    Ix = 0;
                    for i = 1:nx
                        Ix = Ix + f(i,k,j)*dx; %Integrate over x
                    end
                    if j == 1 || j == nz
                        Ixz(k) = Ixz(k) + f(i,k,j)*dz/2;
                    else
                        Ixz(k) = Ixz(k) + f(i,k,j)*dz;
                    end
                end
            end
        end        

        % Integrate f(x,y,z) over y and z
        function Iyz = YZInt_fxyz(f,x,y,z)
            nx = length(x);
            ny = length(y);
            nz = length(z);
            
            dy = y(2) - y(1); %dx defined such that x0 and xNx are the same point for periodicity
            dz = (z(end)-z(1))/(nz-1); %dz defined such that z0 and zNz are NOT the same point
            
        
            Iyz = zeros(1,nx);
            for k = 1:nx
                for j = 1:nz
                    Iy = 0;
                    for i = 1:ny
                        Iy = Iy + f(k,i,j)*dy; %Integrate over y
                    end
                    if j == 1 || j == nz
                       Iyz(k) = Iyz(k) + f(k,i,j)*dz/2;
                    else
                       Iyz(k) = Iyz(k) + f(k,i,j)*dz;
                    end
                end
            end
        end    


        % Space Averagers
        function Avxy = Avxy(f,x,y,z)
            A = (max(x) + (x(2) - x(1)))*(max(y) + (y(2) - y(1))); %Lx*Ly
            Avxy = Calc.XYInt_fxyz(f,x,y,z)./A;
        end
        function Avxz = Avxz(f,x,y,z)
            A = (max(x) + (x(2) - x(1)))*max(z); %Lx*Lz
            Avxz = Calc.XZInt_fxyz(f,x,y,z)./A;
        end
        function Avyz = Avyz(f,x,y,z)
            A = (max(y) + (y(2) - y(1)))*max(z); %Ly*Lz
            Avyz = Calc.YZInt_fxyz(f,x,y,z)./A;
        end
        function Avxyz = Avxyz(f,x,y,z)
            V = (max(x) + (x(2) - x(1)))*(max(y) + (y(2) - y(1)))*max(z); %Lx*Ly*Lz
            Avxyz = Calc.MVInt(f,x,y,z)./V;
        end
        function Avx = Avx(f,x,y,z)
            L = (max(x) + (x(2) - x(1))); %Lx
            Avx = Calc.XInt_fxyz(f,x,y,z)./L;
        end
        function Avy = Avy(f,x,y,z)
            L = (max(y) + (y(2) - y(1))); %Ly
            Avy = Calc.YInt_fxyz(f,x,y,z)./L;
        end
        function Avz = Avz(f,x,y,z)
            L = max(z); %Lz
            Avz = Calc.ZInt_fxyz(f,x,y,z)./L;
        end

        % Time Averager
        function TA = TimeAv(f,t,t0,t1)
        
        i0 = find(t == t0);
        i1 = find(t == t1);
        
        T = t1 - t0;
        
        %Use Riemann sum to find time integral of f.
        I = f(i0)*(t(i0+1) - t(i0));
        for i = i0+1:i1
            I = I + f(i)*(t(i+1) - t(i));
        end
        
        TA = I/T;
        
        end
        %Vector Calc and Vector Ops
        %Cross Product
        function [crsx, crsy, crsz] = crss(a1,a2,a3,b1,b2,b3)
            crsx = a2.*b3 - a3.*b2;
            crsy = a3.*b1 - a1.*b3;
            crsz = a1.*b2 - a2.*b1;
        end
        
        %Curl
        function [crlx, crly, crlz] = crl(b1,b2,b3,x,y,z)
            crlx = Calc.Par_y4(b3,x,y,z) - Calc.Par_z4(b2,x,y,z);
            crly = Calc.Par_z4(b1,x,y,z) - Calc.Par_x4(b3,x,y,z);
            crlz = Calc.Par_x4(b2,x,y,z) - Calc.Par_y4(b1,x,y,z);
        end


        %2D -- 3D Conversion
        function A3 = DimCon2_3(A2,nx,ny,nz,IndVar)
            %IndVar is the variable for which the array is independent
            %(e.g. an array varying in x and y only would have IndVar =
            %'z'. [It must be a string])
            A2 = squeeze(A2);
            A3 = zeros(nx,ny,nz);
            for ix = 1:nx
                for iy = 1:ny
                    for iz = 1:nz
                        switch IndVar
                            case 'x'
                                i1 = iy;
                                i2 = iz;
                            case 'y'
                                i1 = ix;
                                i2 = iz;
                            case 'z'
                                i1 = ix;
                                i2 = iy;
                        end
                        A3(ix,iy,iz) = A2(i1,i2);
                    end
                end
            end
        end

        %1D -- 3D Conversion
        function A3 = DimCon1_3(A1,nx,ny,nz,DepVar)
            %DepVar is the single variable for which the array is dependent
            %(unlike in the 2D -- 3D conversion where it is the only
            %variable that isn't depended upon).
            A1 = squeeze(A1);
            A3 = zeros(nx,ny,nz);
            for ix = 1:nx
                for iy = 1:ny
                    for iz = 1:nz
                        switch DepVar
                            case 'x'
                                i1 = ix;
                            case 'y'
                                i1 = iy;
                            case 'z'
                                i1 = iz;
                        end
                        A3(ix,iy,iz) = A1(i1);
                    end
                end
            end
        end
%-----------------
    end
end
