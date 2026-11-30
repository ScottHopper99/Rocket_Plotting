classdef ConfigPresets
    methods (Static)
        function Config = ConfigPreset1()
        %% Plotting Routine Configuration Settings -- Preset 1
            %Time Series Plot Flags [Options: 0 = Off, 1 = On]:
                EK = 1; %Kinetic energy
                EM = 1; EM_Renormalised = 1;    %Magnetic energy, Renormalised magnetic energy
                Nu = 1; %Nusselt number
                E0Flag = 1; %Calculate and plot lines for equilibrium energies. [Options: 0 -- Off, 1 -- On (assuming static background), 2 -- On (assuming time-dependent background)]
        
                umax = 1; umin = 1; %Max(u_x), Min(u_x)
                vmax = 1; vmin = 1; %Max(u_y), Min(u_y)
                wmax = 1; wmin = 1; %Max(u_z), Min(u_z)
            
                bxmax = 1; bxmin = 1; %Max(B_x), Min(B_x)
                bymax = 1; bymin = 1; %Max(B_y), Min(B_y)
                bzmax = 1; bzmin = 1; %Max(B_z), Min(B_z)
        
                AllOff = false; %If true, then all time series plots are turned off by default. Otherwise, they are individually controlled by the flags above.  
                
                CustTS = 1; %Custom time series (defined in TSfunc.m). Note that this is unaffected by AllOff. [Options: 0 -- Off, 1 -- On, 2 -- On with time derivative (only applies when TS is a function of t only), 3 -- 1D plots at various snapshots with legend (used when averaging is over only 2 spatial coordinates and there are various data points in time).]
                    PresetFlag = [3.3,6]; %Preset flag for CustTS. Choose from the options listed in UsefulNotes.txt (or see comment in TSfunc.m).
                                    %If a vector such as [0, 1] is provided, the code will produce multiple time series plots.
                                        %Commonly Used Values for PresetFlag:
                                        %0 -- Custom function
                                        %1.1 -- xy average of ux over time
                                        %2.1 -- xy average of sqrt(F)Bx over time
                                        %3.3 -- Volume average of uz^2 over time
                                        %6 -- Volume average of Reynolds - Maxwell stress tensor zx component
                                        %9 -- Amplified Fx as a function of t (assumes a horizontal field is being wound up from a vertical field)
        
            %Snapshot Plotting Configuration:
                Plot_Mode = 2;  %Plotting mode. [Options: 0 = Off, 1 = Plot individual snapshot, 2 = Animate a series of plots, 3 = Both 1 and 2]
                Plot_Type = 2;  %Type of plot to make. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot]
                PSPlot_Type = 3; %Type of plot to make if producing a power spectrum. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot (default), 4 = scatter plot (experimental)]
                
                Limit_Adaptation = true;   %Set whether vertical and colourbar limits adapt with time or not.
                Custom_Limits = false;   %Set whether custom z limits are used or whether they are set to be the max and min of the function. (Only applies when Limit_Adaptation = false).
                %For Custom_Limits = true (and therefore Limit_Adaptation = false
                %too):
                Upper_Limit = 1;  %Upper custom limit in z
                Lower_Limit = 0; %Lower custom limit in z
                Limit_Tol = 0.01;   %Extra tolerance on zlim bounds to add a little more space around boundaries. (Cannot be bigger than 1!)
        
                %For Plot_Type = 1 (Surface plotting):
                Plot_View = [40,10];   %View of surface plots. [Options: 2 = 2D top-down view, 3 = 3D angled view from default position, [azimuth, elevation] -- gives specific 3D viewing angles]
                    
                %For Plot_Type = 2 (Contour plotting):
                Cont_No = 24;  %Number of contours in contour plot. (Also plays the role of the size of scatter points in a scatter plot if PSPlot_Type = 4 and a power spectrum is being produced).
                
                %For Plot_Mode = 1 (Single snapshot plotting):
                Snap_No = 1;    %Number of snapshot to plot. Enter a time if ReadTimes = true.
            
                %For Plot_Mode = 2 [Animated snapshot plotting], EV Extraction, etc (i.e. anything that needs a series of snapshots):
                Snap_Array = 1:1:2;   %Array of snapshots used. %If ReadTimes = true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]. Else, use the form Initial snapshot number:step interval:final snapshot number or [N1, N2, ... NN]. (If start and end are the same, then Plot_Mode = 1 is assumed instead of 2, and CustTS will produce a single 1D plot in the case where 1 spatial coordinate is not averaged over. If all 3 coordinates are averaged over, it will do nothing)
                AllSnaps = true; SnapSpacing = 10; %AllSnaps = true means the code searches for all .nc files and works out its own array, spacing the numbers with SnapSpacing. (Ignores the above if it is on).
                FPS = 10;   %Frames per second (FPS) of animation (default value is 30)
                CM = 'jet'; %Colourmap [Options: 'jet', 'parula', 'turbo', etc (there are others too, so see the options MATLAB offers)]
        
        
                %Plotted Quantity:
                Quant = 'da';    %Quantity to plot. [Options: (Can provide as vector in the form {'Q1', 'Q2', ...}, or just use single quantities. Names defined as: 'u' (u_x),'v' (u_y), 'w' (u_z), 'a' (b_x), 'b' (b_y), 'c' (b_z), 'r' (rho), 't' (T), 'du' (u_x pert.), 'da' (b_x pert.), 'dc' (b_z pert.), 'dr' (rho pert.), 'dt' (T pert.), 'ps' (power spectrum {of u_z}), 'g' (Custom function -- see g_def.m)]. Note that if a vector is supplied, then all other settings pertaining to snapshot plotting will be the same for all plots except for the coordinates settings, which can be setup to cover various different quantities.
                HC = 'y';   %Horizontal coordinate. [Options: 'x', 'y', 'K' (must set VC to 'L')] 
                VC = 'z';   %Vertical coordinate. [Options: 'y', 'z', 'L' (must set HC to 'K')]
                Fixed_Coord_Index = 1; %Index of fixed coordinate array (e.g. for x and y above, setting this to a given value i plots the function defined in Quant as a function of x and y at z = z_i. If 'mp' is used, then it automatically selects the mid-plane of that axis. If 'end' is used, then it automatically selects the end of the array.)
                        IntFlag = 1; %Read any number in Fixed_Coord_Index as an integer (1 -- default) or decimal (0).
                AvFixedCoord = 0; %1D averaging on (1)/ off (0). (Especially recommended if plotting power spectrum). If on, then the fixed coordinate will be averaged over, producing a 3D matrix composed of a 2D matrix replicated to each entry for the fixed coordinate. The resultant plots will then choose the entry in this 3D matrix corresponding to Fixed_Coord_Index (though all other indices will be the same).
                Custom_HVLimits = false; %Set whether custom horizontal (x) and vertical (y) limits are used or whether they are set to be the max and min of the function. If turned off, then limits will default to min and max of the space vectors
                CustomHLims = [-50,50]; %Custom horizontal limits vector. Only apply when Custom_HVLimits is true.
                CustomVLims = [-150.0,150.0]; %Custom vertical limits vector. Only apply when Custom_HVLimits is true.
				WNUnitMode = 0; %Mode for wavenumber units when plotting power spectra. [Options: 0 -- Default mode (i.e. just normal numbers), 1 -- Multiples of pi (i.e. kx and ky axes become multiples of pi), 2 -- kx and ky axes become wavelengths instead (i.e. 2pi/kx and 2pi/ky)]
                Norm_Flag = false; %If true, then all quantities are normalised by the maximum when plotting snapshots. Especially useful for plotting power spectra.
        
            %Data Scales [Options: 'linear' (Default) -- Plots data normally, 'log' -- Plots data logarithmically, 'log-log' -- Produces a log-log plot]:
            % This controls the scales of the data being plotted. (Note that all log scales are base-10).
            SS_DataScale = 'linear'; %Snapshot plots [Also has the option of 'log3' for a 'log-log-log' plot as 'log' plots log of vertical axis only but 'log-log' plots log of horizontal axes only]
            TS_DataScale = 'linear'; %Time series plots
            CTS_DataScale = {'log','linear'}; %Custom time series plots. Provide a vector of the form {'scale', 'scale'} for multiple custom time series plots.
        
            %File Options:
            Video_Mode = 2; %Video file mode. [Options: 1 = Saves as MP4 (better for Windows), 2 = Saves as AVI (better for Linux), 3 = Save as individual snapshots (not recommended for large numbers of snapshots)]
            Figure_Mode = 1;     %Figure file mode. [Options: 0 = Saves as fig, 1 = Saves as fig & PNG, 2 = Saves as fig and data]
        
        
            %EF & EV Extraction Settings:
            EF_EV_Flag = 0; %Flag for turning EF and EV extraction on/ off. [Options: 0 = Off, 1 = On, 2 = Dispersion relation extraction on]
            EF_Snap_No = 1;   %Number of the snapshot used to extract eigenfunction. Use a time if ReadTime = true.
            Linear_Departure_Time = 100;    %The value of t which we assign as the end of the linear phase. (Used in time-averaging integration for EV extraction).
            Wavenumber_Mode = 1;    %Method for obtaining wavenumbers for EF extraction. [Options: 0 -- Assume kx = 2pi/Lx, ky = 2pi/Ly, 1 -- Calculate wavenumbers via Fourier transforms (useful for boxes larger than 1 wavelength), 2 -- Manually define values for kx and ky)
            NRKData = 'NoNRK'; %Configuration of MRI NRK data (for NRK directory). [Options: '00Deg', '30Deg', '60Deg', 'NoNRK' (turns NRK data off), 'Autom' (automatically chooses the correct data based on phi)]
                %For EF_EV_Flag = 2:
                EFGen = true; %Generate all EFs too so we may use them in NRK
                PSAmp = 0.01; %Power spectrum threshold amplitude. Modes in the normalised power spectrum below this value will be ignroed and treated as noise.
        
        
            %3D Flow/ Field Streamlines Plotting Configuration:
            %Uses the same SnapsVec array as normal snapshot plotting. Also uses
            %the same FPS for animation.
            StreamFlag = 0; %Flag to control 3D streamline plotting. [Options: 0 -- Off, 1 -- plot flow, 2 -- plot field].
            NS = 4; %Number of streamline seeds per dimension (4 is default)
            StreamView = 3; %View orientation. [Options: 3 -- Normal 3D view, Custom (see note about Plot_View above as it is the same thing but exclusive to the streamline plots)]
            StreamDims = [1,1,1]; %Flags for turning on (1)/ off (0) individual dimensions of the flow/ field in the plot. Takes the form [xFlag,yFlag,zFlag]. If xFlag = 0.5, then only the perturbation to ux/ Bx is plotted (i.e. background flow is removed). If StreamFlag is 2 (i.e. using field) then same applies to z component as we can have a background Bz in some simulations.
            %If Custom_HVLims used above, then they will also be applied here too.
            %They must therefore be for x and y only if they are being used.


			%Isosurface Plotting Configuration:
			ISFlag = 0; %Flag for controlling isosurface plotting. [Options: 0 -- Off, 1 -- Layered isosurface plotting on, 2 -- Capped isosurface (i.e. isovolume) plotting on, 3 -- Full volume plotting]
			ISCutoff = 0;%Threshold on magnitude of isosurface plot data shown. Below this value, isosurfaces of either sign are ignored. 0 by default.
				Cutoff_PC = false; %If true, then ISCutoff's value becomes a percentage (written as a percentage, not a decimal) of the maximum of the absolute value at any given time (as opposed to being an actual value for the cutoff). False by default.
			%-- Isosurface plotting uses the quantity defined for Quant, but plots isosurfaces for all 3 spatial dimensions. 
			%-- It also makes use of Cont_No to define the number of isosurfaces. Limits defined by the same system as clims and zlims, with magnitude cutoff defined by ISCutoff.
			%-- Uses the same snapshots provided for the SnapsVec (i.e. Snap_Array above)
			%-- Will do a single plot or a movie depending on the settings chosen in Plot_Mode
			%-- Replaces whatever snapshot plotting was being carried out already
		 
			
		%% Data Directories
			Data_Directory = '..';    %Main data directory
			Save_Directory = fullfile('..','Figs');    %Figure saving directory


		%% Other Physical Parameters:
		%Some parameters are not produced by P3D (as of version 10 and before).
		%They must therefore be stipulated here.
		Shear_b = 10.0; %The b scaling for the shear (typically 5 or 10). (Only needed if not using 'Av' below and data is from P3D code older than Version 11).
		BackgroundFieldType = 'Av'; %Type of background state/ field. [Options: 'Av' -- xy average of everything. Other options only affect how background field is defined, with everything defined analytically. These options are: 'U' -- Uniform horizontal field, 'S' -- Sech^2 horizontal field, 'St' -- Sech^2 horizontal and evolving in time, 'C' -- Custom (to be defined in BG.m file)] (All except 'Av' require manual definition of vertical field component) 
							  

		%% Other Settings:
		SnapTimes = 1;  %If on (1), then the code will check to see if SnapTimesList.txt exists in SaveDirectory. If it doesn't, then it will create it by extracting the time of every snapshot in the DataDirectory. If it does exist, then it will check if the latest snapshots are accounted for in it. If not, then it will add their times. If off (0), then it won't do anything.
		ReadTimes = false; %If true, then all snapshots are read as time values instead of snapshot numbers, and the snapshot number nearest to the time will be found.
						   %If true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]
						   %Note that this doesn't work for the snap array when AllSnaps = true or when SnapTimes = 0.
            TimeListFormat = 1; %Defines the format in which time lists are provided into Snap_Array when ReadTimes = true. [Options 1 -- [Start Time, End Time, Snapshot spacing] (default), 2 -- [Time 1, Time 2, Time 3, ...]]
		%% Collating all quantities here for parsing into main plotting code:
		%(DO NOT EDIT UNLESS A NEW PARAMETER HAS BEEN ADDED)


		Config.ISFlag = ISFlag; Config.ISCutoff = ISCutoff; Config.ISCutoffPC = Cutoff_PC;

		Config.WNUnitMode = WNUnitMode; Config.Norm_Flag = Norm_Flag;


        Config.DataDirectory = Data_Directory;
        Config.SaveDirectory = Save_Directory;
        Config.EK_flag = EK;
        Config.EM_flag = EM;
        Config.EM_Renorm_flag = EM_Renormalised;
        Config.Nuss_flag = Nu;
        Config.E0_flag = E0Flag;
        
        Config.umax_flag = umax;
        Config.umin_flag = umin;
        Config.vmax_flag = vmax;
        Config.vmin_flag = vmin;
        Config.wmax_flag = wmax;
        Config.wmin_flag = wmin;
        
        Config.bxmax_flag = bxmax;
        Config.bxmin_flag = bxmin;
        Config.bymax_flag = bymax;
        Config.bymin_flag = bymin;
        Config.bzmax_flag = bzmax;
        Config.bzmin_flag = bzmin;
        
        Config.AllTSOff = AllOff;
        Config.CustTS = CustTS;
        
        Config.Plt_mode = Plot_Mode;
        Config.Mode1_snapno = Snap_No;
        Config.SnapsArray = Snap_Array;
        
        Config.Plt_quantity = Quant;
        Config.H_coor = HC;
        Config.V_coor = VC;
        Config.F_coor_Ind = Fixed_Coord_Index;
        Config.View_index = Plot_View;
        Config.FPS = FPS;
        Config.Plot_Type = Plot_Type;
        Config.ContNo = Cont_No;
        
        Config.VM = Video_Mode;
        Config.PNG_flag = Figure_Mode;
        
        Config.EF_Extraction_Setting = EF_EV_Flag;
        Config.NRKDirectoryLat = NRKData;
        Config.EFSnapNo = EF_Snap_No;
        Config.SnapTime_Flag = SnapTimes;
        
        Config.AllSnaps = AllSnaps;
        Config.SnapSpacing = SnapSpacing;
        
        %%EMF Flag: (EMF obsolete now as custom time series can take care of it)
        %EMF_Flag = 0;   %Flag for turning EMF extraction on/ off. [Options: 0 = Off, 1 = Function of z and t only on, 2 = Function of t only on]. (Uses the same start & end snaps and number of countours as defined for snapshot plotting).
        Config.EMF_Flag = 0;
        
        Config.Lin_Dep_Time = Linear_Departure_Time;
        
        Config.WN_Mode = Wavenumber_Mode;
        
        Config.Limit_Adaptation = Limit_Adaptation;
        
        Config.Custom_Limits = Custom_Limits;
        
        Config.UpperLim = Upper_Limit;
        Config.LowerLim = Lower_Limit;
        
        Config.Custom_HVLimits = Custom_HVLimits;
        Config.HLims = CustomHLims;
        Config.VLims = CustomVLims;
        
        Config.Shear_b = Shear_b;
        Config.BGFT = BackgroundFieldType;
        
        Config.AvFixedCoord = AvFixedCoord;
        
        Config.SSDS = SS_DataScale;
        Config.TSDS = TS_DataScale;
        Config.CTSDS = CTS_DataScale;
        
        Config.CM = CM;
        
        Config.PSPlot_Type = PSPlot_Type;
        
        Config.CTSPreset = PresetFlag;
        
        Config.IFlag = IntFlag;
        
        
        Config.StreamFlag = StreamFlag;
        Config.NS = NS;
        Config.StreamView = StreamView;
        Config.StreamDims = StreamDims;
        
        Config.ReadTimes = ReadTimes; Config.TLF = TimeListFormat;
        
        Config.EFGen = EFGen;
        Config.PSAmp = PSAmp;
        Config.Limit_Tol = Limit_Tol;
        end
        
        function Config = ConfigPreset2()
        %% Plotting Routine Configuration Settings -- Preset 2
            %Time Series Plot Flags [Options: 0 = Off, 1 = On]:
                EK = 1; %Kinetic energy
                EM = 1; EM_Renormalised = 1;    %Magnetic energy, Renormalised magnetic energy
                Nu = 1; %Nusselt number
                E0Flag = 0; %Calculate and plot lines for equilibrium energies. [Options: 0 -- Off, 1 -- On (assuming static background), 2 -- On (assuming time-dependent background)]
        
                umax = 1; umin = 1; %Max(u_x), Min(u_x)
                vmax = 1; vmin = 1; %Max(u_y), Min(u_y)
                wmax = 1; wmin = 1; %Max(u_z), Min(u_z)
            
                bxmax = 1; bxmin = 1; %Max(B_x), Min(B_x)
                bymax = 1; bymin = 1; %Max(B_y), Min(B_y)
                bzmax = 1; bzmin = 1; %Max(B_z), Min(B_z)
        
                AllOff = false; %If true, then all time series plots are turned off by default. Otherwise, they are individually controlled by the flags above.  
                
                CustTS = 1; %Custom time series (defined in TSfunc.m). Note that this is unaffected by AllOff. [Options: 0 -- Off, 1 -- On, 2 -- On with time derivative (only applies when TS is a function of t only), 3 -- 1D plots at various snapshots with legend (used when averaging is over only 2 spatial coordinates and there are various data points in time).]
                    PresetFlag = [1.1,2.1,3.3,6,9]; %Preset flag for CustTS. Choose from the options listed in UsefulNotes.txt (or see comment in TSfunc.m).
                                    %If a vector such as [0, 1] is provided, the code will produce multiple time series plots.
                                        %Commonly Used Values for PresetFlag:
                                        %0 -- Custom function
                                        %1.1 -- xy average of ux over time
                                        %2.1 -- xy average of sqrt(F)Bx over time
                                        %3.3 -- Volume average of uz^2 over time
                                        %6 -- Volume average of Reynolds - Maxwell stress tensor zx component
                                        %9 -- Amplified Fx as a function of t (assumes a horizontal field is being wound up from a vertical field)
        
            %Snapshot Plotting Configuration:
                Plot_Mode = 2;  %Plotting mode. [Options: 0 = Off, 1 = Plot individual snapshot, 2 = Animate a series of plots, 3 = Both 1 and 2]
                Plot_Type = 2;  %Type of plot to make. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot]
                PSPlot_Type = 3; %Type of plot to make if producing a power spectrum. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot (default), 4 = scatter plot (experimental)]
                
                Limit_Adaptation = true;   %Set whether vertical and colourbar limits adapt with time or not.
                Custom_Limits = false;   %Set whether custom z limits are used or whether they are set to be the max and min of the function. (Only applies when Limit_Adaptation = false).
                %For Custom_Limits = true (and therefore Limit_Adaptation = false
                %too):
                Upper_Limit = 1;  %Upper custom limit in z
                Lower_Limit = 0; %Lower custom limit in z
                Limit_Tol = 0.01;   %Extra tolerance on zlim bounds to add a little more space around boundaries. (Cannot be bigger than 1!)
        
                %For Plot_Type = 1 (Surface plotting):
                Plot_View = [40,10];   %View of surface plots. [Options: 2 = 2D top-down view, 3 = 3D angled view from default position, [azimuth, elevation] -- gives specific 3D viewing angles]
                    
                %For Plot_Type = 2 (Contour plotting):
                Cont_No = 24;  %Number of contours in contour plot. (Also plays the role of the size of scatter points in a scatter plot if PSPlot_Type = 4 and a power spectrum is being produced).
                
                %For Plot_Mode = 1 (Single snapshot plotting):
                Snap_No = 1;    %Number of snapshot to plot. Enter a time if ReadTimes = true.
            
                %For Plot_Mode = 2 [Animated snapshot plotting], EV Extraction, etc (i.e. anything that needs a series of snapshots):
                Snap_Array = 1:1:2;   %Array of snapshots used. %If ReadTimes = true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]. Else, use the form Initial snapshot number:step interval:final snapshot number or [N1, N2, ... NN]. (If start and end are the same, then Plot_Mode = 1 is assumed instead of 2, and CustTS will produce a single 1D plot in the case where 1 spatial coordinate is not averaged over. If all 3 coordinates are averaged over, it will do nothing)
                AllSnaps = true; SnapSpacing = 10; %AllSnaps = true means the code searches for all .nc files and works out its own array, spacing the numbers with SnapSpacing. (Ignores the above if it is on).
                FPS = 10;   %Frames per second (FPS) of animation (default value is 30)
                CM = 'jet'; %Colourmap [Options: 'jet', 'parula', 'turbo', etc (there are others too, so see the options MATLAB offers)]
        
        
                %Plotted Quantity:
                Quant = 'da';    %Quantity to plot. [Options: (Can provide as vector in the form {'Q1', 'Q2', ...}, or just use single quantities. Names defined as: 'u' (u_x),'v' (u_y), 'w' (u_z), 'a' (b_x), 'b' (b_y), 'c' (b_z), 'r' (rho), 't' (T), 'du' (u_x pert.), 'da' (b_x pert.), 'dc' (b_z pert.), 'dr' (rho pert.), 'dt' (T pert.), 'ps' (power spectrum {of u_z}), 'g' (Custom function -- see g_def.m)]. Note that if a vector is supplied, then all other settings pertaining to snapshot plotting will be the same for all plots except for the coordinates settings, which can be setup to cover various different quantities.
                HC = 'y';   %Horizontal coordinate. [Options: 'x', 'y', 'K' (must set VC to 'L')] 
                VC = 'z';   %Vertical coordinate. [Options: 'y', 'z', 'L' (must set HC to 'K')]
                Fixed_Coord_Index = 1; %Index of fixed coordinate array (e.g. for x and y above, setting this to a given value i plots the function defined in Quant as a function of x and y at z = z_i. If 'mp' is used, then it automatically selects the mid-plane of that axis. If 'end' is used, then it automatically selects the end of the array.)
                        IntFlag = 1; %Read any number in Fixed_Coord_Index as an integer (1 -- default) or decimal (0).
                AvFixedCoord = 0; %1D averaging on (1)/ off (0). (Especially recommended if plotting power spectrum). If on, then the fixed coordinate will be averaged over, producing a 3D matrix composed of a 2D matrix replicated to each entry for the fixed coordinate. The resultant plots will then choose the entry in this 3D matrix corresponding to Fixed_Coord_Index (though all other indices will be the same).
                Custom_HVLimits = false; %Set whether custom horizontal (x) and vertical (y) limits are used or whether they are set to be the max and min of the function. If turned off, then limits will default to min and max of the space vectors
                CustomHLims = [-50,50]; %Custom horizontal limits vector. Only apply when Custom_HVLimits is true.
                CustomVLims = [-150.0,150.0]; %Custom vertical limits vector. Only apply when Custom_HVLimits is true.
				WNUnitMode = 0; %Mode for wavenumber units when plotting power spectra. [Options: 0 -- Default mode (i.e. just normal numbers), 1 -- Multiples of pi (i.e. kx and ky axes become multiples of pi), 2 -- kx and ky axes become wavelengths instead (i.e. 2pi/kx and 2pi/ky)]
                Norm_Flag = false; %If true, then all quantities are normalised by the maximum when plotting snapshots. Especially useful for plotting power spectra.
        
            %Data Scales [Options: 'linear' (Default) -- Plots data normally, 'log' -- Plots data logarithmically, 'log-log' -- Produces a log-log plot]:
            % This controls the scales of the data being plotted. (Note that all log scales are base-10).
            SS_DataScale = 'linear'; %Snapshot plots [Also has the option of 'log3' for a 'log-log-log' plot as 'log' plots log of vertical axis only but 'log-log' plots log of horizontal axes only]
            TS_DataScale = 'linear'; %Time series plots
            CTS_DataScale = {'linear','linear','log','linear','linear'}; %Custom time series plots. Provide a vector of the form {'scale', 'scale'} for multiple custom time series plots.
        
            %File Options:
            Video_Mode = 2; %Video file mode. [Options: 1 = Saves as MP4 (better for Windows), 2 = Saves as AVI (better for Linux), 3 = Save as individual snapshots (not recommended for large numbers of snapshots)]
            Figure_Mode = 1;     %Figure file mode. [Options: 0 = Saves as fig, 1 = Saves as fig & PNG, 2 = Saves as fig and data]
        
        
            %EF & EV Extraction Settings:
            EF_EV_Flag = 0; %Flag for turning EF and EV extraction on/ off. [Options: 0 = Off, 1 = On, 2 = Dispersion relation extraction on]
            EF_Snap_No = 1;   %Number of the snapshot used to extract eigenfunction. Use a time if ReadTime = true.
            Linear_Departure_Time = 100;    %The value of t which we assign as the end of the linear phase. (Used in time-averaging integration for EV extraction).
            Wavenumber_Mode = 1;    %Method for obtaining wavenumbers for EF extraction. [Options: 0 -- Assume kx = 2pi/Lx, ky = 2pi/Ly, 1 -- Calculate wavenumbers via Fourier transforms (useful for boxes larger than 1 wavelength), 2 -- Manually define values for kx and ky)
            NRKData = 'NoNRK'; %Configuration of MRI NRK data (for NRK directory). [Options: '00Deg', '30Deg', '60Deg', 'NoNRK' (turns NRK data off), 'Autom' (automatically chooses the correct data based on phi)]
                %For EF_EV_Flag = 2:
                EFGen = true; %Generate all EFs too so we may use them in NRK
                PSAmp = 0.01; %Power spectrum threshold amplitude. Modes in the normalised power spectrum below this value will be ignroed and treated as noise.
        
        
            %3D Flow/ Field Streamlines Plotting Configuration:
            %Uses the same SnapsVec array as normal snapshot plotting. Also uses
            %the same FPS for animation.
            StreamFlag = 0; %Flag to control 3D streamline plotting. [Options: 0 -- Off, 1 -- plot flow, 2 -- plot field].
            NS = 4; %Number of streamline seeds per dimension (4 is default)
            StreamView = 3; %View orientation. [Options: 3 -- Normal 3D view, Custom (see note about Plot_View above as it is the same thing but exclusive to the streamline plots)]
            StreamDims = [1,1,1]; %Flags for turning on (1)/ off (0) individual dimensions of the flow/ field in the plot. Takes the form [xFlag,yFlag,zFlag]. If xFlag = 0.5, then only the perturbation to ux/ Bx is plotted (i.e. background flow is removed). If StreamFlag is 2 (i.e. using field) then same applies to z component as we can have a background Bz in some simulations.
            %If Custom_HVLims used above, then they will also be applied here too.
            %They must therefore be for x and y only if they are being used.


			%Isosurface Plotting Configuration:
			ISFlag = 0; %Flag for controlling isosurface plotting. [Options: 0 -- Off, 1 -- Layered isosurface plotting on, 2 -- Capped isosurface (i.e. isovolume) plotting on, 3 -- Full volume plotting]
			ISCutoff = 0;%Threshold on magnitude of isosurface plot data shown. Below this value, isosurfaces of either sign are ignored. 0 by default.
				Cutoff_PC = false; %If true, then ISCutoff's value becomes a percentage (written as a percentage, not a decimal) of the maximum of the absolute value at any given time (as opposed to being an actual value for the cutoff). False by default.
			%-- Isosurface plotting uses the quantity defined for Quant, but plots isosurfaces for all 3 spatial dimensions. 
			%-- It also makes use of Cont_No to define the number of isosurfaces. Limits defined by the same system as clims and zlims, with magnitude cutoff defined by ISCutoff.
			%-- Uses the same snapshots provided for the SnapsVec (i.e. Snap_Array above)
			%-- Will do a single plot or a movie depending on the settings chosen in Plot_Mode
			%-- Replaces whatever snapshot plotting was being carried out already
		 
			
		%% Data Directories
			Data_Directory = '..';    %Main data directory
			Save_Directory = fullfile('..','Figs');    %Figure saving directory


		%% Other Physical Parameters:
		%Some parameters are not produced by P3D (as of version 10 and before).
		%They must therefore be stipulated here.
		Shear_b = 10.0; %The b scaling for the shear (typically 5 or 10). (Only needed if not using 'Av' below and data is from P3D code older than Version 11).
		BackgroundFieldType = 'Av'; %Type of background state/ field. [Options: 'Av' -- xy average of everything. Other options only affect how background field is defined, with everything defined analytically. These options are: 'U' -- Uniform horizontal field, 'S' -- Sech^2 horizontal field, 'St' -- Sech^2 horizontal and evolving in time, 'C' -- Custom (to be defined in BG.m file)] (All except 'Av' require manual definition of vertical field component) 
							  

		%% Other Settings:
		SnapTimes = 1;  %If on (1), then the code will check to see if SnapTimesList.txt exists in SaveDirectory. If it doesn't, then it will create it by extracting the time of every snapshot in the DataDirectory. If it does exist, then it will check if the latest snapshots are accounted for in it. If not, then it will add their times. If off (0), then it won't do anything.
		ReadTimes = false; %If true, then all snapshots are read as time values instead of snapshot numbers, and the snapshot number nearest to the time will be found.
						   %If true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]
						   %Note that this doesn't work for the snap array when AllSnaps = true or when SnapTimes = 0.
            TimeListFormat = 1; %Defines the format in which time lists are provided into Snap_Array when ReadTimes = true. [Options 1 -- [Start Time, End Time, Snapshot spacing] (default), 2 -- [Time 1, Time 2, Time 3, ...]]
		%% Collating all quantities here for parsing into main plotting code:
		%(DO NOT EDIT UNLESS A NEW PARAMETER HAS BEEN ADDED)


		Config.ISFlag = ISFlag; Config.ISCutoff = ISCutoff; Config.ISCutoffPC = Cutoff_PC;

		Config.WNUnitMode = WNUnitMode; Config.Norm_Flag = Norm_Flag;
		
        Config.DataDirectory = Data_Directory;
        Config.SaveDirectory = Save_Directory;
        Config.EK_flag = EK;
        Config.EM_flag = EM;
        Config.EM_Renorm_flag = EM_Renormalised;
        Config.Nuss_flag = Nu;
        Config.E0_flag = E0Flag;
        
        Config.umax_flag = umax;
        Config.umin_flag = umin;
        Config.vmax_flag = vmax;
        Config.vmin_flag = vmin;
        Config.wmax_flag = wmax;
        Config.wmin_flag = wmin;
        
        Config.bxmax_flag = bxmax;
        Config.bxmin_flag = bxmin;
        Config.bymax_flag = bymax;
        Config.bymin_flag = bymin;
        Config.bzmax_flag = bzmax;
        Config.bzmin_flag = bzmin;
        
        Config.AllTSOff = AllOff;
        Config.CustTS = CustTS;
        
        Config.Plt_mode = Plot_Mode;
        Config.Mode1_snapno = Snap_No;
        Config.SnapsArray = Snap_Array;
        
        Config.Plt_quantity = Quant;
        Config.H_coor = HC;
        Config.V_coor = VC;
        Config.F_coor_Ind = Fixed_Coord_Index;
        Config.View_index = Plot_View;
        Config.FPS = FPS;
        Config.Plot_Type = Plot_Type;
        Config.ContNo = Cont_No;
        
        Config.VM = Video_Mode;
        Config.PNG_flag = Figure_Mode;
        
        Config.EF_Extraction_Setting = EF_EV_Flag;
        Config.NRKDirectoryLat = NRKData;
        Config.EFSnapNo = EF_Snap_No;
        Config.SnapTime_Flag = SnapTimes;
        
        Config.AllSnaps = AllSnaps;
        Config.SnapSpacing = SnapSpacing;
        
        %%EMF Flag: (EMF obsolete now as custom time series can take care of it)
        %EMF_Flag = 0;   %Flag for turning EMF extraction on/ off. [Options: 0 = Off, 1 = Function of z and t only on, 2 = Function of t only on]. (Uses the same start & end snaps and number of countours as defined for snapshot plotting).
        Config.EMF_Flag = 0;
        
        Config.Lin_Dep_Time = Linear_Departure_Time;
        
        Config.WN_Mode = Wavenumber_Mode;
        
        Config.Limit_Adaptation = Limit_Adaptation;
        
        Config.Custom_Limits = Custom_Limits;
        
        Config.UpperLim = Upper_Limit;
        Config.LowerLim = Lower_Limit;
        
        Config.Custom_HVLimits = Custom_HVLimits;
        Config.HLims = CustomHLims;
        Config.VLims = CustomVLims;
        
        Config.Shear_b = Shear_b;
        Config.BGFT = BackgroundFieldType;
        
        Config.AvFixedCoord = AvFixedCoord;
        
        Config.SSDS = SS_DataScale;
        Config.TSDS = TS_DataScale;
        Config.CTSDS = CTS_DataScale;
        
        Config.CM = CM;
        
        Config.PSPlot_Type = PSPlot_Type;
        
        Config.CTSPreset = PresetFlag;
        
        Config.IFlag = IntFlag;
        
        
        Config.StreamFlag = StreamFlag;
        Config.NS = NS;
        Config.StreamView = StreamView;
        Config.StreamDims = StreamDims;
        
        Config.ReadTimes = ReadTimes; Config.TLF = TimeListFormat;
        
        Config.EFGen = EFGen;
        Config.PSAmp = PSAmp;
        Config.Limit_Tol = Limit_Tol;
        end
        
        function Config = ConfigPreset3()
        %% Plotting Routine Configuration Settings -- Preset 3
            %Time Series Plot Flags [Options: 0 = Off, 1 = On]:
                EK = 1; %Kinetic energy
                EM = 0; EM_Renormalised = 0;    %Magnetic energy, Renormalised magnetic energy
                Nu = 1; %Nusselt number
                E0Flag = 1; %Calculate and plot lines for equilibrium energies. [Options: 0 -- Off, 1 -- On (assuming static background), 2 -- On (assuming time-dependent background)]
        
                umax = 1; umin = 1; %Max(u_x), Min(u_x)
                vmax = 1; vmin = 1; %Max(u_y), Min(u_y)
                wmax = 1; wmin = 1; %Max(u_z), Min(u_z)
            
                bxmax = 0; bxmin = 0; %Max(B_x), Min(B_x)
                bymax = 0; bymin = 0; %Max(B_y), Min(B_y)
                bzmax = 0; bzmin = 0; %Max(B_z), Min(B_z)
        
                AllOff = false; %If true, then all time series plots are turned off by default. Otherwise, they are individually controlled by the flags above.  
                
                CustTS = 1; %Custom time series (defined in TSfunc.m). Note that this is unaffected by AllOff. [Options: 0 -- Off, 1 -- On, 2 -- On with time derivative (only applies when TS is a function of t only), 3 -- 1D plots at various snapshots with legend (used when averaging is over only 2 spatial coordinates and there are various data points in time).]
                    PresetFlag = [1.1,3.3,6]; %Preset flag for CustTS. Choose from the options listed in UsefulNotes.txt (or see comment in TSfunc.m).
                                    %If a vector such as [0, 1] is provided, the code will produce multiple time series plots.
                                        %Commonly Used Values for PresetFlag:
                                        %0 -- Custom function
                                        %1.1 -- xy average of ux over time
                                        %2.1 -- xy average of sqrt(F)Bx over time
                                        %3.3 -- Volume average of uz^2 over time
                                        %6 -- Volume average of Reynolds - Maxwell stress tensor zx component
                                        %9 -- Amplified Fx as a function of t (assumes a horizontal field is being wound up from a vertical field)
        
            %Snapshot Plotting Configuration:
                Plot_Mode = 2;  %Plotting mode. [Options: 0 = Off, 1 = Plot individual snapshot, 2 = Animate a series of plots, 3 = Both 1 and 2]
                Plot_Type = 2;  %Type of plot to make. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot]
                PSPlot_Type = 3; %Type of plot to make if producing a power spectrum. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot (default), 4 = scatter plot (experimental)]
                
                Limit_Adaptation = true;   %Set whether vertical and colourbar limits adapt with time or not.
                Custom_Limits = false;   %Set whether custom z limits are used or whether they are set to be the max and min of the function. (Only applies when Limit_Adaptation = false).
                %For Custom_Limits = true (and therefore Limit_Adaptation = false
                %too):
                Upper_Limit = 1;  %Upper custom limit in z
                Lower_Limit = 0; %Lower custom limit in z
                Limit_Tol = 0.01;   %Extra tolerance on zlim bounds to add a little more space around boundaries. (Cannot be bigger than 1!)
        
                %For Plot_Type = 1 (Surface plotting):
                Plot_View = [40,10];   %View of surface plots. [Options: 2 = 2D top-down view, 3 = 3D angled view from default position, [azimuth, elevation] -- gives specific 3D viewing angles]
                    
                %For Plot_Type = 2 (Contour plotting):
                Cont_No = 24;  %Number of contours in contour plot. (Also plays the role of the size of scatter points in a scatter plot if PSPlot_Type = 4 and a power spectrum is being produced).
                
                %For Plot_Mode = 1 (Single snapshot plotting):
                Snap_No = 1;    %Number of snapshot to plot. Enter a time if ReadTimes = true.
            
                %For Plot_Mode = 2 [Animated snapshot plotting], EV Extraction, etc (i.e. anything that needs a series of snapshots):
                Snap_Array = 1:1:2;   %Array of snapshots used. %If ReadTimes = true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]. Else, use the form Initial snapshot number:step interval:final snapshot number or [N1, N2, ... NN]. (If start and end are the same, then Plot_Mode = 1 is assumed instead of 2, and CustTS will produce a single 1D plot in the case where 1 spatial coordinate is not averaged over. If all 3 coordinates are averaged over, it will do nothing)
                AllSnaps = true; SnapSpacing = 2; %AllSnaps = true means the code searches for all .nc files and works out its own array, spacing the numbers with SnapSpacing. (Ignores the above if it is on).
                FPS = 10;   %Frames per second (FPS) of animation (default value is 30)
                CM = 'jet'; %Colourmap [Options: 'jet', 'parula', 'turbo', etc (there are others too, so see the options MATLAB offers)]
        
        
                %Plotted Quantity:
                Quant = 'w';    %Quantity to plot. [Options: (Can provide as vector in the form {'Q1', 'Q2', ...}, or just use single quantities. Names defined as: 'u' (u_x),'v' (u_y), 'w' (u_z), 'a' (b_x), 'b' (b_y), 'c' (b_z), 'r' (rho), 't' (T), 'du' (u_x pert.), 'da' (b_x pert.), 'dc' (b_z pert.), 'dr' (rho pert.), 'dt' (T pert.), 'ps' (power spectrum {of u_z}), 'g' (Custom function -- see g_def.m)]. Note that if a vector is supplied, then all other settings pertaining to snapshot plotting will be the same for all plots except for the coordinates settings, which can be setup to cover various different quantities.
                HC = 'y';   %Horizontal coordinate. [Options: 'x', 'y', 'K' (must set VC to 'L')] 
                VC = 'z';   %Vertical coordinate. [Options: 'y', 'z', 'L' (must set HC to 'K')]
                Fixed_Coord_Index = 1; %Index of fixed coordinate array (e.g. for x and y above, setting this to a given value i plots the function defined in Quant as a function of x and y at z = z_i. If 'mp' is used, then it automatically selects the mid-plane of that axis. If 'end' is used, then it automatically selects the end of the array.)
                        IntFlag = 1; %Read any number in Fixed_Coord_Index as an integer (1 -- default) or decimal (0).
                AvFixedCoord = 0; %1D averaging on (1)/ off (0). (Especially recommended if plotting power spectrum). If on, then the fixed coordinate will be averaged over, producing a 3D matrix composed of a 2D matrix replicated to each entry for the fixed coordinate. The resultant plots will then choose the entry in this 3D matrix corresponding to Fixed_Coord_Index (though all other indices will be the same).
                Custom_HVLimits = false; %Set whether custom horizontal (x) and vertical (y) limits are used or whether they are set to be the max and min of the function. If turned off, then limits will default to min and max of the space vectors
                CustomHLims = [-50,50]; %Custom horizontal limits vector. Only apply when Custom_HVLimits is true.
                CustomVLims = [-150.0,150.0]; %Custom vertical limits vector. Only apply when Custom_HVLimits is true.
				WNUnitMode = 0; %Mode for wavenumber units when plotting power spectra. [Options: 0 -- Default mode (i.e. just normal numbers), 1 -- Multiples of pi (i.e. kx and ky axes become multiples of pi), 2 -- kx and ky axes become wavelengths instead (i.e. 2pi/kx and 2pi/ky)]
                Norm_Flag = false; %If true, then all quantities are normalised by the maximum when plotting snapshots. Especially useful for plotting power spectra.
        
            %Data Scales [Options: 'linear' (Default) -- Plots data normally, 'log' -- Plots data logarithmically, 'log-log' -- Produces a log-log plot]:
            % This controls the scales of the data being plotted. (Note that all log scales are base-10).
            SS_DataScale = 'linear'; %Snapshot plots [Also has the option of 'log3' for a 'log-log-log' plot as 'log' plots log of vertical axis only but 'log-log' plots log of horizontal axes only]
            TS_DataScale = 'linear'; %Time series plots
            CTS_DataScale = {'linear','log','linear'}; %Custom time series plots. Provide a vector of the form {'scale', 'scale'} for multiple custom time series plots.
        
            %File Options:
            Video_Mode = 2; %Video file mode. [Options: 1 = Saves as MP4 (better for Windows), 2 = Saves as AVI (better for Linux), 3 = Save as individual snapshots (not recommended for large numbers of snapshots)]
            Figure_Mode = 1;     %Figure file mode. [Options: 0 = Saves as fig, 1 = Saves as fig & PNG, 2 = Saves as fig and data]
        
        
            %EF & EV Extraction Settings:
            EF_EV_Flag = 0; %Flag for turning EF and EV extraction on/ off. [Options: 0 = Off, 1 = On, 2 = Dispersion relation extraction on]
            EF_Snap_No = 1;   %Number of the snapshot used to extract eigenfunction. Use a time if ReadTime = true.
            Linear_Departure_Time = 100;    %The value of t which we assign as the end of the linear phase. (Used in time-averaging integration for EV extraction).
            Wavenumber_Mode = 1;    %Method for obtaining wavenumbers for EF extraction. [Options: 0 -- Assume kx = 2pi/Lx, ky = 2pi/Ly, 1 -- Calculate wavenumbers via Fourier transforms (useful for boxes larger than 1 wavelength), 2 -- Manually define values for kx and ky)
            NRKData = 'NoNRK'; %Configuration of MRI NRK data (for NRK directory). [Options: '00Deg', '30Deg', '60Deg', 'NoNRK' (turns NRK data off), 'Autom' (automatically chooses the correct data based on phi)]
                %For EF_EV_Flag = 2:
                EFGen = true; %Generate all EFs too so we may use them in NRK
                PSAmp = 0.01; %Power spectrum threshold amplitude. Modes in the normalised power spectrum below this value will be ignroed and treated as noise.
        
        
            %3D Flow/ Field Streamlines Plotting Configuration:
            %Uses the same SnapsVec array as normal snapshot plotting. Also uses
            %the same FPS for animation.
            StreamFlag = 0; %Flag to control 3D streamline plotting. [Options: 0 -- Off, 1 -- plot flow, 2 -- plot field].
            NS = 4; %Number of streamline seeds per dimension (4 is default)
            StreamView = 3; %View orientation. [Options: 3 -- Normal 3D view, Custom (see note about Plot_View above as it is the same thing but exclusive to the streamline plots)]
            StreamDims = [1,1,1]; %Flags for turning on (1)/ off (0) individual dimensions of the flow/ field in the plot. Takes the form [xFlag,yFlag,zFlag]. If xFlag = 0.5, then only the perturbation to ux/ Bx is plotted (i.e. background flow is removed). If StreamFlag is 2 (i.e. using field) then same applies to z component as we can have a background Bz in some simulations.
            %If Custom_HVLims used above, then they will also be applied here too.
            %They must therefore be for x and y only if they are being used.


			%Isosurface Plotting Configuration:
			ISFlag = 0; %Flag for controlling isosurface plotting. [Options: 0 -- Off, 1 -- Layered isosurface plotting on, 2 -- Capped isosurface (i.e. isovolume) plotting on, 3 -- Full volume plotting]
			ISCutoff = 0;%Threshold on magnitude of isosurface plot data shown. Below this value, isosurfaces of either sign are ignored. 0 by default.
				Cutoff_PC = false; %If true, then ISCutoff's value becomes a percentage (written as a percentage, not a decimal) of the maximum of the absolute value at any given time (as opposed to being an actual value for the cutoff). False by default.
			%-- Isosurface plotting uses the quantity defined for Quant, but plots isosurfaces for all 3 spatial dimensions. 
			%-- It also makes use of Cont_No to define the number of isosurfaces. Limits defined by the same system as clims and zlims, with magnitude cutoff defined by ISCutoff.
			%-- Uses the same snapshots provided for the SnapsVec (i.e. Snap_Array above)
			%-- Will do a single plot or a movie depending on the settings chosen in Plot_Mode
			%-- Replaces whatever snapshot plotting was being carried out already
		 
			
		%% Data Directories
			Data_Directory = '..';    %Main data directory
			Save_Directory = fullfile('..','Figs');    %Figure saving directory


		%% Other Physical Parameters:
		%Some parameters are not produced by P3D (as of version 10 and before).
		%They must therefore be stipulated here.
		Shear_b = 10.0; %The b scaling for the shear (typically 5 or 10). (Only needed if not using 'Av' below and data is from P3D code older than Version 11).
		BackgroundFieldType = 'Av'; %Type of background state/ field. [Options: 'Av' -- xy average of everything. Other options only affect how background field is defined, with everything defined analytically. These options are: 'U' -- Uniform horizontal field, 'S' -- Sech^2 horizontal field, 'St' -- Sech^2 horizontal and evolving in time, 'C' -- Custom (to be defined in BG.m file)] (All except 'Av' require manual definition of vertical field component) 
							  

		%% Other Settings:
		SnapTimes = 1;  %If on (1), then the code will check to see if SnapTimesList.txt exists in SaveDirectory. If it doesn't, then it will create it by extracting the time of every snapshot in the DataDirectory. If it does exist, then it will check if the latest snapshots are accounted for in it. If not, then it will add their times. If off (0), then it won't do anything.
		ReadTimes = false; %If true, then all snapshots are read as time values instead of snapshot numbers, and the snapshot number nearest to the time will be found.
						   %If true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]
						   %Note that this doesn't work for the snap array when AllSnaps = true or when SnapTimes = 0.
            TimeListFormat = 1; %Defines the format in which time lists are provided into Snap_Array when ReadTimes = true. [Options 1 -- [Start Time, End Time, Snapshot spacing] (default), 2 -- [Time 1, Time 2, Time 3, ...]]
		%% Collating all quantities here for parsing into main plotting code:
		%(DO NOT EDIT UNLESS A NEW PARAMETER HAS BEEN ADDED)


		Config.ISFlag = ISFlag; Config.ISCutoff = ISCutoff; Config.ISCutoffPC = Cutoff_PC;

		Config.WNUnitMode = WNUnitMode; Config.Norm_Flag = Norm_Flag;
		
        Config.DataDirectory = Data_Directory;
        Config.SaveDirectory = Save_Directory;
        Config.EK_flag = EK;
        Config.EM_flag = EM;
        Config.EM_Renorm_flag = EM_Renormalised;
        Config.Nuss_flag = Nu;
        Config.E0_flag = E0Flag;
        
        Config.umax_flag = umax;
        Config.umin_flag = umin;
        Config.vmax_flag = vmax;
        Config.vmin_flag = vmin;
        Config.wmax_flag = wmax;
        Config.wmin_flag = wmin;
        
        Config.bxmax_flag = bxmax;
        Config.bxmin_flag = bxmin;
        Config.bymax_flag = bymax;
        Config.bymin_flag = bymin;
        Config.bzmax_flag = bzmax;
        Config.bzmin_flag = bzmin;
        
        Config.AllTSOff = AllOff;
        Config.CustTS = CustTS;
        
        Config.Plt_mode = Plot_Mode;
        Config.Mode1_snapno = Snap_No;
        Config.SnapsArray = Snap_Array;
        
        Config.Plt_quantity = Quant;
        Config.H_coor = HC;
        Config.V_coor = VC;
        Config.F_coor_Ind = Fixed_Coord_Index;
        Config.View_index = Plot_View;
        Config.FPS = FPS;
        Config.Plot_Type = Plot_Type;
        Config.ContNo = Cont_No;
        
        Config.VM = Video_Mode;
        Config.PNG_flag = Figure_Mode;
        
        Config.EF_Extraction_Setting = EF_EV_Flag;
        Config.NRKDirectoryLat = NRKData;
        Config.EFSnapNo = EF_Snap_No;
        Config.SnapTime_Flag = SnapTimes;
        
        Config.AllSnaps = AllSnaps;
        Config.SnapSpacing = SnapSpacing;
        
        %%EMF Flag: (EMF obsolete now as custom time series can take care of it)
        %EMF_Flag = 0;   %Flag for turning EMF extraction on/ off. [Options: 0 = Off, 1 = Function of z and t only on, 2 = Function of t only on]. (Uses the same start & end snaps and number of countours as defined for snapshot plotting).
        Config.EMF_Flag = 0;
        
        Config.Lin_Dep_Time = Linear_Departure_Time;
        
        Config.WN_Mode = Wavenumber_Mode;
        
        Config.Limit_Adaptation = Limit_Adaptation;
        
        Config.Custom_Limits = Custom_Limits;
        
        Config.UpperLim = Upper_Limit;
        Config.LowerLim = Lower_Limit;
        
        Config.Custom_HVLimits = Custom_HVLimits;
        Config.HLims = CustomHLims;
        Config.VLims = CustomVLims;
        
        Config.Shear_b = Shear_b;
        Config.BGFT = BackgroundFieldType;
        
        Config.AvFixedCoord = AvFixedCoord;
        
        Config.SSDS = SS_DataScale;
        Config.TSDS = TS_DataScale;
        Config.CTSDS = CTS_DataScale;
        
        Config.CM = CM;
        
        Config.PSPlot_Type = PSPlot_Type;
        
        Config.CTSPreset = PresetFlag;
        
        Config.IFlag = IntFlag;
        
        
        Config.StreamFlag = StreamFlag;
        Config.NS = NS;
        Config.StreamView = StreamView;
        Config.StreamDims = StreamDims;
        
        Config.ReadTimes = ReadTimes; Config.TLF = TimeListFormat;
        
        Config.EFGen = EFGen;
        Config.PSAmp = PSAmp;
        Config.Limit_Tol = Limit_Tol;
        end

        function Config = ConfigPreset4()
        %% Plotting Routine Configuration Settings -- Preset 4
            %Time Series Plot Flags [Options: 0 = Off, 1 = On]:
                EK = 1; %Kinetic energy
                EM = 1; EM_Renormalised = 0;    %Magnetic energy, Renormalised magnetic energy
                Nu = 0; %Nusselt number
                E0Flag = 0; %Calculate and plot lines for equilibrium energies. [Options: 0 -- Off, 1 -- On (assuming static background), 2 -- On (assuming time-dependent background)]
        
                umax = 0; umin = 0; %Max(u_x), Min(u_x)
                vmax = 0; vmin = 0; %Max(u_y), Min(u_y)
                wmax = 0; wmin = 0; %Max(u_z), Min(u_z)
            
                bxmax = 0; bxmin = 0; %Max(B_x), Min(B_x)
                bymax = 0; bymin = 0; %Max(B_y), Min(B_y)
                bzmax = 0; bzmin = 0; %Max(B_z), Min(B_z)
        
                AllOff = false; %If true, then all time series plots are turned off by default. Otherwise, they are individually controlled by the flags above.  
                
                CustTS = 1; %Custom time series (defined in TSfunc.m). Note that this is unaffected by AllOff. [Options: 0 -- Off, 1 -- On, 2 -- On with time derivative (only applies when TS is a function of t only), 3 -- 1D plots at various snapshots with legend (used when averaging is over only 2 spatial coordinates and there are various data points in time).]
                    PresetFlag = [1.1,1.2,1.3,2.1,2.2,2.3,3.3,9,10.0,10.1,10.2,10.3]; %Preset flag for CustTS. Choose from the options listed in UsefulNotes.txt (or see comment in TSfunc.m).
                                    %If a vector such as [0, 1] is provided, the code will produce multiple time series plots.
                                        %Commonly Used Values for PresetFlag:
                                        %0 -- Custom function
                                        %1.1 -- xy average of ux over time
                                        %2.1 -- xy average of sqrt(F)Bx over time
                                        %3.3 -- Volume average of uz^2 over time
                                        %6 -- Volume average of Reynolds - Maxwell stress tensor zx component
                                        %9 -- Amplified Fx as a function of t (assumes a horizontal field is being wound up from a vertical field)
        
            %Snapshot Plotting Configuration:
                Plot_Mode = 2;  %Plotting mode. [Options: 0 = Off, 1 = Plot individual snapshot, 2 = Animate a series of plots, 3 = Both 1 and 2]
                Plot_Type = 2;  %Type of plot to make. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot]
                PSPlot_Type = 3; %Type of plot to make if producing a power spectrum. [Options: 1 = Surface plot, 2 = contour plot, 3 = image plot (default), 4 = scatter plot (experimental)]
                
                Limit_Adaptation = true;   %Set whether vertical and colourbar limits adapt with time or not.
                Custom_Limits = false;   %Set whether custom z limits are used or whether they are set to be the max and min of the function. (Only applies when Limit_Adaptation = false).
                %For Custom_Limits = true (and therefore Limit_Adaptation = false
                %too):
                Upper_Limit = 1;  %Upper custom limit in z
                Lower_Limit = 0; %Lower custom limit in z
                Limit_Tol = 0.01;   %Extra tolerance on zlim bounds to add a little more space around boundaries. (Cannot be bigger than 1!)
        
                %For Plot_Type = 1 (Surface plotting):
                Plot_View = [42,12];   %View of surface plots. [Options: 2 = 2D top-down view, 3 = 3D angled view from default position, [azimuth, elevation] -- gives specific 3D viewing angles]
                    
                %For Plot_Type = 2 (Contour plotting):
                Cont_No = 30;  %Number of contours in contour plot. (Also plays the role of the size of scatter points in a scatter plot if PSPlot_Type = 4 and a power spectrum is being produced).
                
                %For Plot_Mode = 1 (Single snapshot plotting):
                Snap_No = 1;    %Number of snapshot to plot. Enter a time if ReadTimes = true.
            
                %For Plot_Mode = 2 [Animated snapshot plotting], EV Extraction, etc (i.e. anything that needs a series of snapshots):
                Snap_Array = 1:1:2;   %Array of snapshots used. %If ReadTimes = true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]. Else, use the form Initial snapshot number:step interval:final snapshot number or [N1, N2, ... NN]. (If start and end are the same, then Plot_Mode = 1 is assumed instead of 2, and CustTS will produce a single 1D plot in the case where 1 spatial coordinate is not averaged over. If all 3 coordinates are averaged over, it will do nothing)
                AllSnaps = true; SnapSpacing = 20; %AllSnaps = true means the code searches for all .nc files and works out its own array, spacing the numbers with SnapSpacing. (Ignores the above if it is on).
                FPS = 10;   %Frames per second (FPS) of animation (default value is 30)
                CM = 'jet'; %Colourmap [Options: 'jet', 'parula', 'turbo', etc (there are others too, so see the options MATLAB offers)]
        
        
                %Plotted Quantity:
                Quant = {'da','w'};    %Quantity to plot. [Options: (Can provide as vector in the form {'Q1', 'Q2', ...}, or just use single quantities. Names defined as: 'u' (u_x),'v' (u_y), 'w' (u_z), 'a' (b_x), 'b' (b_y), 'c' (b_z), 'r' (rho), 't' (T), 'du' (u_x pert.), 'da' (b_x pert.), 'dc' (b_z pert.), 'dr' (rho pert.), 'dt' (T pert.), 'ps' (power spectrum {of u_z}), 'g' (Custom function -- see g_def.m)]. Note that if a vector is supplied, then all other settings pertaining to snapshot plotting will be the same for all plots except for the coordinates settings, which can be setup to cover various different quantities.
                HC = 'y';   %Horizontal coordinate. [Options: 'x', 'y', 'K' (must set VC to 'L')] 
                VC = 'z';   %Vertical coordinate. [Options: 'y', 'z', 'L' (must set HC to 'K')]
                Fixed_Coord_Index = 1; %Index of fixed coordinate array (e.g. for x and y above, setting this to a given value i plots the function defined in Quant as a function of x and y at z = z_i. If 'mp' is used, then it automatically selects the mid-plane of that axis. If 'end' is used, then it automatically selects the end of the array.)
                        IntFlag = 1; %Read any number in Fixed_Coord_Index as an integer (1 -- default) or decimal (0).
                AvFixedCoord = 0; %1D averaging on (1)/ off (0). (Especially recommended if plotting power spectrum). If on, then the fixed coordinate will be averaged over, producing a 3D matrix composed of a 2D matrix replicated to each entry for the fixed coordinate. The resultant plots will then choose the entry in this 3D matrix corresponding to Fixed_Coord_Index (though all other indices will be the same).
                Custom_HVLimits = false; %Set whether custom horizontal (x) and vertical (y) limits are used or whether they are set to be the max and min of the function. If turned off, then limits will default to min and max of the space vectors
                CustomHLims = [-50,50]; %Custom horizontal limits vector. Only apply when Custom_HVLimits is true.
                CustomVLims = [-150.0,150.0]; %Custom vertical limits vector. Only apply when Custom_HVLimits is true.
				WNUnitMode = 0; %Mode for wavenumber units when plotting power spectra. [Options: 0 -- Default mode (i.e. just normal numbers), 1 -- Multiples of pi (i.e. kx and ky axes become multiples of pi), 2 -- kx and ky axes become wavelengths instead (i.e. 2pi/kx and 2pi/ky)]
                Norm_Flag = false; %If true, then all quantities are normalised by the maximum when plotting snapshots. Especially useful for plotting power spectra.
        
            %Data Scales [Options: 'linear' (Default) -- Plots data normally, 'log' -- Plots data logarithmically, 'log-log' -- Produces a log-log plot]:
            % This controls the scales of the data being plotted. (Note that all log scales are base-10).
            SS_DataScale = 'linear'; %Snapshot plots [Also has the option of 'log3' for a 'log-log-log' plot as 'log' plots log of vertical axis only but 'log-log' plots log of horizontal axes only]
            TS_DataScale = 'linear'; %Time series plots
            CTS_DataScale = {'linear','linear','linear','linear','linear','linear','log','linear','linear','linear','linear','linear'}; %Custom time series plots. Provide a vector of the form {'scale', 'scale'} for multiple custom time series plots.
        
            %File Options:
            Video_Mode = 2; %Video file mode. [Options: 1 = Saves as MP4 (better for Windows), 2 = Saves as AVI (better for Linux), 3 = Save as individual snapshots (not recommended for large numbers of snapshots)]
            Figure_Mode = 1;     %Figure file mode. [Options: 0 = Saves as fig, 1 = Saves as fig & PNG, 2 = Saves as fig and data]
        
        
            %EF & EV Extraction Settings:
            EF_EV_Flag = 0; %Flag for turning EF and EV extraction on/ off. [Options: 0 = Off, 1 = On, 2 = Dispersion relation extraction on]
            EF_Snap_No = 1;   %Number of the snapshot used to extract eigenfunction. Use a time if ReadTime = true.
            Linear_Departure_Time = 100;    %The value of t which we assign as the end of the linear phase. (Used in time-averaging integration for EV extraction).
            Wavenumber_Mode = 1;    %Method for obtaining wavenumbers for EF extraction. [Options: 0 -- Assume kx = 2pi/Lx, ky = 2pi/Ly, 1 -- Calculate wavenumbers via Fourier transforms (useful for boxes larger than 1 wavelength), 2 -- Manually define values for kx and ky)
            NRKData = 'NoNRK'; %Configuration of MRI NRK data (for NRK directory). [Options: '00Deg', '30Deg', '60Deg', 'NoNRK' (turns NRK data off), 'Autom' (automatically chooses the correct data based on phi)]
                %For EF_EV_Flag = 2:
                EFGen = true; %Generate all EFs too so we may use them in NRK
                PSAmp = 0.01; %Power spectrum threshold amplitude. Modes in the normalised power spectrum below this value will be ignroed and treated as noise.
        
        
            %3D Flow/ Field Streamlines Plotting Configuration:
            %Uses the same SnapsVec array as normal snapshot plotting. Also uses
            %the same FPS for animation.
            StreamFlag = 0; %Flag to control 3D streamline plotting. [Options: 0 -- Off, 1 -- plot flow, 2 -- plot field].
            NS = 4; %Number of streamline seeds per dimension (4 is default)
            StreamView = 3; %View orientation. [Options: 3 -- Normal 3D view, Custom (see note about Plot_View above as it is the same thing but exclusive to the streamline plots)]
            StreamDims = [1,1,1]; %Flags for turning on (1)/ off (0) individual dimensions of the flow/ field in the plot. Takes the form [xFlag,yFlag,zFlag]. If xFlag = 0.5, then only the perturbation to ux/ Bx is plotted (i.e. background flow is removed). If StreamFlag is 2 (i.e. using field) then same applies to z component as we can have a background Bz in some simulations.
            %If Custom_HVLims used above, then they will also be applied here too.
            %They must therefore be for x and y only if they are being used.


			%Isosurface Plotting Configuration:
			ISFlag = 0; %Flag for controlling isosurface plotting. [Options: 0 -- Off, 1 -- Layered isosurface plotting on, 2 -- Capped isosurface (i.e. isovolume) plotting on, 3 -- Full volume plotting]
			ISCutoff = 0;%Threshold on magnitude of isosurface plot data shown. Below this value, isosurfaces of either sign are ignored. 0 by default.
				Cutoff_PC = false; %If true, then ISCutoff's value becomes a percentage (written as a percentage, not a decimal) of the maximum of the absolute value at any given time (as opposed to being an actual value for the cutoff). False by default.
			%-- Isosurface plotting uses the quantity defined for Quant, but plots isosurfaces for all 3 spatial dimensions. 
			%-- It also makes use of Cont_No to define the number of isosurfaces. Limits defined by the same system as clims and zlims, with magnitude cutoff defined by ISCutoff.
			%-- Uses the same snapshots provided for the SnapsVec (i.e. Snap_Array above)
			%-- Will do a single plot or a movie depending on the settings chosen in Plot_Mode
			%-- Replaces whatever snapshot plotting was being carried out already
		 
			
		%% Data Directories
			Data_Directory = '..';    %Main data directory
			Save_Directory = fullfile('..','Figs');    %Figure saving directory


		%% Other Physical Parameters:
		%Some parameters are not produced by P3D (as of version 10 and before).
		%They must therefore be stipulated here.
		Shear_b = 10.0; %The b scaling for the shear (typically 5 or 10). (Only needed if not using 'Av' below and data is from P3D code older than Version 11).
		BackgroundFieldType = 'Av'; %Type of background state/ field. [Options: 'Av' -- xy average of everything. Other options only affect how background field is defined, with everything defined analytically. These options are: 'U' -- Uniform horizontal field, 'S' -- Sech^2 horizontal field, 'St' -- Sech^2 horizontal and evolving in time, 'C' -- Custom (to be defined in BG.m file)] (All except 'Av' require manual definition of vertical field component) 
							  

		%% Other Settings:
		SnapTimes = 1;  %If on (1), then the code will check to see if SnapTimesList.txt exists in SaveDirectory. If it doesn't, then it will create it by extracting the time of every snapshot in the DataDirectory. If it does exist, then it will check if the latest snapshots are accounted for in it. If not, then it will add their times. If off (0), then it won't do anything.
		ReadTimes = false; %If true, then all snapshots are read as time values instead of snapshot numbers, and the snapshot number nearest to the time will be found.
						   %If true, then enter Snap_Array in the form [Start Time, End Time, Snapshot spacing]
						   %Note that this doesn't work for the snap array when AllSnaps = true or when SnapTimes = 0.
            TimeListFormat = 1; %Defines the format in which time lists are provided into Snap_Array when ReadTimes = true. [Options 1 -- [Start Time, End Time, Snapshot spacing] (default), 2 -- [Time 1, Time 2, Time 3, ...]]
		%% Collating all quantities here for parsing into main plotting code:
		%(DO NOT EDIT UNLESS A NEW PARAMETER HAS BEEN ADDED)


		Config.ISFlag = ISFlag; Config.ISCutoff = ISCutoff; Config.ISCutoffPC = Cutoff_PC;

		Config.WNUnitMode = WNUnitMode; Config.Norm_Flag = Norm_Flag;
		
        Config.DataDirectory = Data_Directory;
        Config.SaveDirectory = Save_Directory;
        Config.EK_flag = EK;
        Config.EM_flag = EM;
        Config.EM_Renorm_flag = EM_Renormalised;
        Config.Nuss_flag = Nu;
        Config.E0_flag = E0Flag;
        
        Config.umax_flag = umax;
        Config.umin_flag = umin;
        Config.vmax_flag = vmax;
        Config.vmin_flag = vmin;
        Config.wmax_flag = wmax;
        Config.wmin_flag = wmin;
        
        Config.bxmax_flag = bxmax;
        Config.bxmin_flag = bxmin;
        Config.bymax_flag = bymax;
        Config.bymin_flag = bymin;
        Config.bzmax_flag = bzmax;
        Config.bzmin_flag = bzmin;
        
        Config.AllTSOff = AllOff;
        Config.CustTS = CustTS;
        
        Config.Plt_mode = Plot_Mode;
        Config.Mode1_snapno = Snap_No;
        Config.SnapsArray = Snap_Array;
        
        Config.Plt_quantity = Quant;
        Config.H_coor = HC;
        Config.V_coor = VC;
        Config.F_coor_Ind = Fixed_Coord_Index;
        Config.View_index = Plot_View;
        Config.FPS = FPS;
        Config.Plot_Type = Plot_Type;
        Config.ContNo = Cont_No;
        
        Config.VM = Video_Mode;
        Config.PNG_flag = Figure_Mode;
        
        Config.EF_Extraction_Setting = EF_EV_Flag;
        Config.NRKDirectoryLat = NRKData;
        Config.EFSnapNo = EF_Snap_No;
        Config.SnapTime_Flag = SnapTimes;
        
        Config.AllSnaps = AllSnaps;
        Config.SnapSpacing = SnapSpacing;
        
        %%EMF Flag: (EMF obsolete now as custom time series can take care of it)
        %EMF_Flag = 0;   %Flag for turning EMF extraction on/ off. [Options: 0 = Off, 1 = Function of z and t only on, 2 = Function of t only on]. (Uses the same start & end snaps and number of countours as defined for snapshot plotting).
        Config.EMF_Flag = 0;
        
        Config.Lin_Dep_Time = Linear_Departure_Time;
        
        Config.WN_Mode = Wavenumber_Mode;
        
        Config.Limit_Adaptation = Limit_Adaptation;
        
        Config.Custom_Limits = Custom_Limits;
        
        Config.UpperLim = Upper_Limit;
        Config.LowerLim = Lower_Limit;
        
        Config.Custom_HVLimits = Custom_HVLimits;
        Config.HLims = CustomHLims;
        Config.VLims = CustomVLims;
        
        Config.Shear_b = Shear_b;
        Config.BGFT = BackgroundFieldType;
        
        Config.AvFixedCoord = AvFixedCoord;
        
        Config.SSDS = SS_DataScale;
        Config.TSDS = TS_DataScale;
        Config.CTSDS = CTS_DataScale;
        
        Config.CM = CM;
        
        Config.PSPlot_Type = PSPlot_Type;
        
        Config.CTSPreset = PresetFlag;
        
        Config.IFlag = IntFlag;
        
        
        Config.StreamFlag = StreamFlag;
        Config.NS = NS;
        Config.StreamView = StreamView;
        Config.StreamDims = StreamDims;
        
        Config.ReadTimes = ReadTimes; Config.TLF = TimeListFormat;
        
        Config.EFGen = EFGen;
        Config.PSAmp = PSAmp;
        Config.Limit_Tol = Limit_Tol;
        end
    end
end

