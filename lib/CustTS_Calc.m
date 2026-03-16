%% Time Series Calculator
function [TArray,TSArray,plt_name,plt_label,SC] = CustTS_Calc(DataDirectory,SnapsVec,func,Pars,x,y,z,BGFT,PresetFlag)
    
    import Calc.* %Import calculus package
   
    %Begin Time Stepping
    NSNAPS = length(SnapsVec);  %Number of snapshots and therefore the number of time points too
    j = 1;
    for i = SnapsVec
        [fj,t,IntFlagx,IntFlagy,IntFlagz,plt_name,plt_label] = func(PresetFlag,BGFT,j,SnapsVec,DataDirectory,Pars,x,y,z);
        if j == 1
            %Use first step to define and checks things which only need
            %done once.

            %Check integral flags are all correctly defined:
            if abs(IntFlagx) > 1
                disp('Integral flags can only be 1 or 0. Setting IntFlagx to 1.')
                IntFlagx = 1;
            end
            if abs(IntFlagy) > 1
                disp('Integral flags can only be 1 or 0. Setting IntFlagy to 1.')
                IntFlagy = 1;
            end  
            if abs(IntFlagz) > 1
                disp('Integral flags can only be 1 or 0. Setting IntFlagz to 1.')
                IntFlagz = 1;
            end  
            if IntFlagx+IntFlagy+IntFlagz > 3
                disp("Can't have more spatial integrals than 3. Defaulting to 3.")
                IntFlagx = 1;
                IntFlagy = 1;
                IntFlagz = 1;    
            end
        
            if IntFlagx+IntFlagy+IntFlagz < 2
                disp("Can't have a time series of two spatial dimensions. Defaulting to a double integral over x and y.")
                IntFlagx = 1;
                IntFlagy = 1;
                IntFlagz = 0;  
            end
        
            D = 4 - (IntFlagx+IntFlagy+IntFlagz);   %Total dimensions (space + time) of time series array (should be either 1 or 2, subject to the constraints above).
        
            %Define averaged integral function I(f)
            dx = x(2) - x(1);
            xmax = max(x) + dx;
            dy = y(2) - y(1);
            ymax = max(y) + dy;
            zmax = max(z);
            if IntFlagx+IntFlagy+IntFlagz == 3
                I = @(f,x,y,z) MVInt(f,x,y,z)./(xmax*ymax*zmax);
                N = 1;
                SC = 'n';   %Set name of remaining spatial coordinate. For no spatial coordinate, it is simply set to 'n' for 'none'.
            elseif IntFlagx == 1 && IntFlagy == 1
                I = @(f,x,y,z) XYInt_fxyz(f,x,y,z)./(xmax*ymax);
                N = length(z);
                SC = 'z';   %Set name of remaining spatial coordinate
            elseif IntFlagx == 1 && IntFlagz == 1
                I = @(f,x,y,z) XZInt_fxyz(f,x,y,z)./(xmax*zmax);
                N = length(y);
                SC = 'y';   %Set name of remaining spatial coordinate
            elseif IntFlagy == 1 && IntFlagz == 1
                I = @(f,x,y,z) YZInt_fxyz(f,x,y,z)./(ymax*zmax);
                N = length(x);
                SC = 'x';   %Set name of remaining spatial coordinate
            else
                disp('Incorrect integral flags provided. Aborting.')
                quit
            end

            %Define data arrays:
            TArray = squeeze(zeros(1,NSNAPS));   %Time array
            TSArray = squeeze(zeros(N,NSNAPS));    %Time series array
        end

        %Spatial integrals
        if D == 1
            TSArray(1,j) = I(fj,x,y,z);
        elseif D == 2
            TSArray(:,j) = I(fj,x,y,z);
            %TSArray(:,j) = TSArray(:,j)./max(abs(TSArray(:,j)));    %Normalises to unity at all t. Uncomment for use.
        else
            disp('Incorrect integral flags provided. Aborting.')
            quit
        end

        %Append time to time array
        TArray(j) = t;

        j = j + 1;  %Increment time index
    end
end