% Automatic Plotting Routine
%Written by Scott J. Hopper.
%Last Updated: 10/07/2026 20:05


%SETUP---------------------------------------------------------------------
addpath(fullfile(pwd, 'lib')); % Add lib subdirectory to path
import Calc.* %Import calculus package
import Plt.* %Import plotting package

disp('Starting plotting routine.') 
disp(datetime) %States date and time at which the algorithm begins.

%-------------------
% FLAGS TO CHANGE MANUALLY
SnapsVecCheckFlag = true; %On by default. Checks that that snapshot vector produced is in ascending order with no duplicates.
DoublePrecisionFilter = false; %Off by default. Removes all single precision data files fron SnapsVec. Does not affect single snapshot plotting.
%-------------------


% Import Plotting Instructions
Configmain = Configfile();
if ischar(Configmain.Preset)
    if strcmp(Configmain.Preset,'Auto')
        %Automatically determine which preset to use (risky and unreliable)
        pth = pwd;
        disp('Warning: Using Auto for Configfile Preset is not reliable and only applicable in specific cases.')
        if contains(pth,'MBI') == false && contains(pth,'MRI') == true
            disp('Assuming simulation is MRI (and that Configfile Preset 1 is setup for MRI).')
            ConfPreset = 1;
        elseif contains(pth,'MBI') == true && contains(pth,'MRI') == false
            disp('Assuming simulation is MBI (and that Configfile Preset 2 is setup for MBI).')
            ConfPreset = 2;
        elseif contains(pth,'HD') == true
            disp('Assuming simulation is HD (and that Configfile Preset 3 is setup for HD).')
            ConfPreset = 3;
        else
            disp('Unable to determine simulation type from file path. Defaulting to no preset.')
            ConfPreset = 0;
        end
    else
        %Default to being 0
        disp('Invalid entry for Configfile Preset. Defaulting to 0.')
        ConfPreset = 0;
    end
else
    ConfPreset = Configmain.Preset;
end

switch ConfPreset
case 1
    %Use Preset 1
    disp('Using Configfile Preset 1')
    Config = ConfigPresets.ConfigPreset1();
case 2
    %Use Preset 2
    disp('Using Configfile Preset 2')
    Config = ConfigPresets.ConfigPreset2();
case 3
    %Use Preset 3
    disp('Using Configfile Preset 3')
    Config = ConfigPresets.ConfigPreset3();
case 4
    %Use Preset 4
    disp('Using Configfile Preset 4')
    Config = ConfigPresets.ConfigPreset4();
otherwise
    %Use default Configfile (typically denoted by case 0, but will
    %apply to any other erroneously entered number)
    Config = Configmain;
end

     
%Directories:
DataDirectory = Config.DataDirectory;
SaveDirectory = Config.SaveDirectory;

if ~exist(DataDirectory, 'dir')
    disp("Can't find data directory. Aborting.")
    quitprotocol()
end
if ~exist(SaveDirectory, 'dir')
    disp("Can't find save directory. Creating it.")
    mkdir(SaveDirectory);
end

%Summary Plot Flags:
EK_flag = Config.EK_flag;
EM_flag = Config.EM_flag;
EM_Renorm_flag = Config.EM_Renorm_flag;    
Nuss_flag = Config.Nuss_flag;
E0Flag = Config.E0_flag;

umax_flag = Config.umax_flag;
umin_flag = Config.umin_flag;
vmax_flag = Config.vmax_flag;
vmin_flag = Config.vmin_flag;
wmax_flag = Config.wmax_flag;
wmin_flag = Config.wmin_flag;

bxmax_flag = Config.bxmax_flag;
bxmin_flag = Config.bxmin_flag;
bymax_flag = Config.bymax_flag;
bymin_flag = Config.bymin_flag;
bzmax_flag = Config.bzmax_flag;
bzmin_flag = Config.bzmin_flag;

AllTSOff = Config.AllTSOff;

RTFlag = Config.ReadTimes; TLF = Config.TLF;
SnapTime_Flag = Config.SnapTime_Flag; %Flag for turning snapshot--time converter on (1) or off (0)
if RTFlag == true
    SnapTime_Flag = 1; %This must be on in order for RTFlag to be true.
    disp('Reading all snapshot values as time values.')
end

TSDatScale = Config.TSDS; %Data scale for normal TS plots
if strcmp(TSDatScale,'linear') == false && strcmp(TSDatScale,'log') == false && strcmp(TSDatScale,'log-log') == false 
    disp('Incorrect value entered for time series data scale. Defaulting to linear')
    TSDatScale = 'linear';
end

Cust_TS_Flag = Config.CustTS;
% CTSDatScale = Config.CTSDS; %Data scale for CustTS plot
% if Cust_TS_Flag > 0
%     if strcmp(CTSDatScale,'linear') == false && strcmp(CTSDatScale,'log') == false && strcmp(CTSDatScale,'log-log') == false 
%         disp('Incorrect value entered for custom time series data scale. Defaulting to linear')
%         CTSDatScale = 'linear';
%     end
% end

SSDatScale = Config.SSDS; %Data scale for main snapshot plot/ movie
if strcmp(SSDatScale,'linear') == false && strcmp(SSDatScale,'log') == false && strcmp(SSDatScale,'log-log') == false && strcmp(SSDatScale,'log3') == false 
    disp('Incorrect value entered for snapshot plot data scale. Defaulting to linear')
    SSDatScale = 'linear';
end

%Snapshot Plotting Info:
Plt_mode = Config.Plt_mode; %If 1, then plot only one snapshot, if 2, then we are animating multiple snapshots

%Read all .nc files
files = dir(fullfile(DataDirectory,'*T16*.nc'));
fileNames = {files.name};
if isempty(fileNames)
    disp('No snapshot data found.')
    disp('Aborting!')
    quitprotocol()
    return;
else
    SnapNumbers = str2double(regexp(fileNames, '(?<=T16_)\d+', 'match', 'once'));
    SnapNumbers = sort(SnapNumbers,2,"ascend");
    %Find Snapshot Times:
    if SnapTime_Flag == 1
        disp('Checking SnapTimesList.txt...')
        if isfile(fullfile(SaveDirectory,'SnapTimesList.txt'))
			STAImport = readmatrix(fullfile(SaveDirectory, 'SnapTimesList.txt'), 'NumHeaderLines', 1, 'Delimiter', 'multiple'); STAImport = STAImport';
            SnapListExists = true;
        else
            STAImport = zeros(3,1);
            SnapListExists = false;
        end
        if (SnapListExists == true) && size(STAImport,1) == 3
            %File exists and has the right dimensions
            if (STAImport(1,end) == SnapNumbers(end))
                %Do nothing as SnapTimesList.txt is up to date
                STArray = STAImport;
            else
                %Update SnapTimesList.txt with the values it is missing
                disp('SnapTimesList.txt outdated. Updating now...')
                STArray = zeros(3,length(SnapNumbers)); %Snapshot Times Array
                if RTFlag == false
                    STArray(1,1:length(STAImport)) = STAImport(1,:); STArray(2,1:length(STAImport)) = STAImport(2,:); STArray(3,1:length(STAImport)) = STAImport(3,:);
                    for i = SnapNumbers(length(STAImport):end)
                        STArray(1,i) = i; %Snapshot number
                        STArray(2,i) = ncread(fullfile(DataDirectory, sprintf('T16_%03d.nc', i)),'time'); %Time of snapshot
                        info = ncinfo(fullfile(DataDirectory, sprintf('T16_%03d.nc', i)),'U');
                        if strcmp(info.Datatype,'single')
                            prec = 1;
                        else
                            prec = 2;
                        end
                        STArray(3,i) = prec; %Precision of snapshot data (1 is single precision and 2 is double precision)
                    end
                else
                    %Needs to be exact so we overwrite the entire thing
                    %just to be safe
                    for i = 1:length(SnapNumbers)
                        j = SnapNumbers(i);
                        STArray(1,i) = j; %Snapshot number
                        STArray(2,i) = ncread(fullfile(DataDirectory, sprintf('T16_%03d.nc', j)),'time'); %Time of snapshot
                        info = ncinfo(fullfile(DataDirectory, sprintf('T16_%03d.nc', j)),'U');
                        if strcmp(info.Datatype,'single')
                            prec = 1;
                        else
                            prec = 2;
                        end
                        STArray(3,i) = prec; %Precision of snapshot data (1 is single precision and 2 is double precision)
                    end
                end
                STC = [{'Snap#' 'Time' 'Prec'}; num2cell(STArray')];
				%Write to file
				writematrix(["Snap#", "Time", "Prec"], fullfile(SaveDirectory, 'SnapTimesList.txt'), 'WriteMode', 'overwrite');
				writematrix(STArray', fullfile(SaveDirectory, 'SnapTimesList.txt'), 'WriteMode', 'append');
                disp('Snapshot Times List:')
                disp(STC)
            end
        else
            %File doesn't exist or is the wrong size. Make it (again) from scratch.
			if size(STAImport,1) ~= 3
    			disp('SnapTimesList.txt does not exist in the correct format.')
			end
			if SnapListExists == false
				disp('SnapTimesList.txt does not exist.')
			end
			disp('Creating new SnapTimesList.txt file...')
            STArray = zeros(3,length(SnapNumbers)); %Snapshot Times Array
            for i = 1:length(SnapNumbers)
                j = SnapNumbers(i);
                STArray(1,i) = j; %Snapshot number
                STArray(2,i) = ncread(fullfile(DataDirectory, sprintf('T16_%03d.nc', j)),'time'); %Time of snapshot
                info = ncinfo(fullfile(DataDirectory, sprintf('T16_%03d.nc', i)),'U');
                if strcmp(info.Datatype,'single')
                    prec = 1;
                else
                    prec = 2;
                end
                STArray(3,i) = prec; %Precision of snapshot data (1 is single precision and 2 is double precision)
            end
            STC =[{'Snap#' 'Time' 'Prec'}; num2cell(STArray')];
			%Write to file
			writematrix(["Snap#", "Time", "Prec"], fullfile(SaveDirectory, 'SnapTimesList.txt'), 'WriteMode', 'overwrite');
			writematrix(STArray', fullfile(SaveDirectory, 'SnapTimesList.txt'), 'WriteMode', 'append');
            disp('Snapshot Times List:')
            disp(STC)
        end
        disp('SnapTimesList.txt up to date.')
        disp('DO NOT MANUALLY EDIT THIS FILE!')

	
	    %FILTER DOUBLE PRECISION SNAPSHOTS OUT OF LISTS
	    if DoublePrecisionFilter == true
		    %Check the size of single and double precision files
		    disp('Filtering out single precision data snapshot files.')
            STArrayFiltered = STArray;
		    SnapNumbersFiltered = SnapNumbers;
		    for j = 1:length(SnapNumbersFiltered)
                prec = STArray(3,j);
			    if prec == 1
				    %Mark entries in filtered SnapNumbers and STArray arrays as NaN so that we can filter them out after
				    SnapNumbersFiltered(j) = NaN;
				    STArrayFiltered(:,j) = NaN;
			    end
		    end
		    %Clean up filtered arrays
		    FilterMask = isnan(SnapNumbersFiltered);
		    SnapNumbersFiltered(FilterMask) = [];
		    STArrayFiltered(:, FilterMask) = []; % Removes the entire column for that snapshot
		    %Replace arrays with filtered versions
		    if length(SnapNumbersFiltered) > 1
			    SnapNumbers = SnapNumbersFiltered;
			    STArray = STArrayFiltered;
		    else
			    disp('Not enough snapshots left when single precision snapshots are removed. Aborting filter and reverting to original array of snapshots.')
			    %Do not replace arrays with filtered versions
		    end
	    end
    end

    if Config.AllSnaps == true
        dN = Config.SnapSpacing;
        if 1 + dN > length(SnapNumbers)
             disp('Not enough snapshots for the assigned snap spacing.')
             disp('Defaulting to a snap spacing of 1')
             dN = 1;            
        end
        SnapsVec = SnapNumbers(1:dN:end);
    else
        if RTFlag == false
            SnapsVec = Config.SnapsArray;
        else
            if TLF ~= 1 && TLF ~= 2
                disp('Incorrect value for TimeListFormat. Setting it to 1 by default.')
                TLF = 1;
            end
            if length(Config.SnapsArray) ~= 3 && TLF == 1
                disp('Too many times for TimeListFormat = 1. Defaulting to TimeListFormat = 2.')
                TLF = 2;
            end
            if length(Config.SnapsArray) == 3 && TLF == 2
                disp('Warning: TimeListFormat = 2 but only 3 entries have been given in Snap_Array. Make sure that you did not intend to enter the 3 values required for TimeListFormat = 1!')
            end
            if length(Config.SnapsArray) < 3
                disp('Incorrect format for ReadTimes = true. Defaulting to false.')
                RTFlag = false;
                SnapsVec = Config.SnapsArray;
            else
                if TLF == 1
                    SnapsVecTimes = Config.SnapsArray; %Reads in a lower and upper time and the spacing between snapshots
                    T_lower = SnapsVecTimes(1); T_upper = SnapsVecTimes(2); dN = int16(SnapsVecTimes(3));
                    [T_lower_actual, T_lower_i] = min(abs(ones(size(SnapNumbers)).*T_lower - STArray(2,:)));
                    [T_upper_actual, T_upper_i] = min(abs(ones(size(SnapNumbers)).*T_upper - STArray(2,:)));
                    S_lower = STArray(1,T_lower_i); S_upper = STArray(1,T_upper_i);
                    if 1 + dN > length(SnapNumbers)
                        disp('Not enough snapshots for the assigned snap spacing.')
                        disp('Defaulting to a snap spacing of 1')
                        dN = 1;            
                    end
                    SnapsVec = SnapNumbers(T_lower_i:dN:T_upper_i);
                else
                    %TLF = 2
                    SnapsVecTimes = Config.SnapsArray;
                    SnapsVec = zeros(1,length(SnapsVecTimes));
                    for i = 1:length(SnapsVecTimes)
                        [T_actual, T_i] = min(abs(ones(size(SnapNumbers)).*SnapsVecTimes(i) - STArray(2,:)));
                        SnapsVec(1,i) = STArray(1,T_i);
                        if i > 1
                            if any(SnapsVecTimes(i) < SnapsVecTimes(1:i-1))
                                error('SnapsVecTimes must be non-decreasing. Encountered a time smaller than a previous entry at index %d.', i)
                            end
                            if any(SnapsVecTimes(i) == SnapsVecTimes(1:i-1))
                                error('No two values in the array can be the same. Encountered a duplucate of an earlier time at index %d.', i')
                            end
                        end
                    end

                end
                
            end
        end
    end


    if SnapsVecCheckFlag == true
        %Ensure that SnapsVec has no duplicates and is in ascending order
        disp('Removing any duplicates and ensuring ascending order in SnapsVec.')
        SnapsVec = unique(SnapsVec,"sorted");
        SnapsVec = sort(SnapsVec,2,"ascend");
    end

	if (DoublePrecisionFilter == true) && (SnapTime_Flag == 0)
		%Filter SnapsVec (used for when SnapTime list is not employed).
		disp('Filtering out single precision data files from SnapsVec.')
		SnapsVecFiltered = SnapsVec;
		for j = 1:length(SnapsVec)
			i = SnapsVec(j);
	       filename = ['T16_', num2str(i, '%03d'), '.nc'];
	       Dat = fullfile(DataDirectory, filename);
			info = ncinfo(Dat, 'U'); %Get precision of data in snapshot. Use ux as the example for the data type.
			prec = info.Datatype;
			if strcmp(prec,'single') == true
				%Mark entry in filtered SnapsVec array for removal by setting value to be NaN.
				SnapsVecFiltered(j) = NaN;
			end
		end
		%Clean up array
		SnapsVecFiltered(isnan(SnapsVecFiltered)) = [];

		%Replace SnapsVec with filtered version
		if length(SnapsVecFiltered) > 1
			SnapsVec = SnapsVecFiltered;
		else
			disp('Not enough snapshots left in SnapsVec array when single precision snapshots are removed. Aborting filter and reverting to original SnapsVec array.')
			%Do not replace SnapsVec with SnapsVecFiltered
		end
	end

    



    if RTFlag == false
        Mode1_snapno = Config.Mode1_snapno; %Snapshot number to plot if Plt_mode = 1
    else
        Mode1_snapnoTime = Config.Mode1_snapno;
        [Mode1_snapnoTime_actual, Mode1_snapno_i] = min(abs(ones(size(SnapNumbers)).*Mode1_snapnoTime - STArray(2,:)));
        Mode1_snapno = STArray(1,Mode1_snapno_i);
    end

    Min_snapno = SnapsVec(1); %Minimum number of all snapshots (e.g. 1 would imply T16_001.nc is the earliest file).
    Mode2_nosnaps = length(SnapsVec); %Total number of snapshots to plot if Plt_mode = 2. Note that it is assumed that all snapshots are consecutive and there are no breaks in the numbering.

    %%%INTERVAL = SnapsVec(2)-SnapsVec(1);
    % if Min_snapno > Mode1_snapno && Plt_mode == 1 %NOT SURE WHAT THIS WAS FOR. COMMENTED OUT FOR NOW. (3.3.26)
    %     disp('Minimum snap number higher than current snap number. Aborting')
    %     quitprotocol()
    % end
    
    if Min_snapno == SnapsVec(end) && (Plt_mode == 2 || Plt_mode == 3)
        %Revert to mode 1 when snaps vector starts and ends at the same number
        Mode1_snapno = Min_snapno;
        Plt_mode = 1;
    end
end

% Quantity [u -- ux, v -- uy, w -- uz, a -- Bx, b -- By, c -- Bz, r -- rho, t -- T]
if iscell(Config.Plt_quantity)
    Pq = Config.Plt_quantity;
else
    Pq = {Config.Plt_quantity};
end
if iscell(Config.H_coor)
    H_coorArr = Config.H_coor;
else
    H_coorArr = {Config.H_coor};
end
if iscell(Config.V_coor)
    V_coorArr = Config.V_coor;
else
    V_coorArr = {Config.V_coor};
end
if isnumeric(Config.F_coor_Ind)
    F_coor_IndArr = Config.F_coor_Ind;
    if Config.IFlag == 1
        %Ensure the value is an integer if it is a number and we want to read
        %in an integer.
        F_coor_IndArr = int16(F_coor_IndArr);
        if all(F_coor_IndArr > 0) == false %Tends to happen if IFlag was mistakenly on with a decimal less than 1, but instead of assuming this is the case, we continue to work with integers, but we set the value to be 1.
            disp('Fixed coordinate index cannot be < 1. Setting it to 1.')
            disp('Be sure to check that you did not intend to use a decimal less than 1. If this is so, then cancel the calculation, set IntFlag to 0 in Configfile.m, and restart the calculation.')
            F_coor_IndArr(F_coor_IndArr < 1) = 1;
        end
    end
else
    if iscell(Config.F_coor_Ind)
        F_coor_IndArr = Config.F_coor_Ind;
    else
        F_coor_IndArr = {Config.F_coor_Ind};
    end
    if (all(contains(F_coor_IndArr,'mp') == false)) && (all(contains(F_coor_IndArr,'end') == false))
        disp('Cannot use strings other than mp or end in fixed coordinate array.')
    end
end

% Ensure Pq, H_coorArr, V_coorArr, and F_coor_IndArrall have the same number of elements.
NoQuants = max([numel(Pq),numel(F_coor_IndArr)]); %If we have multiple values of z or multiple quantities, then all other parameters are replicated to meet whichever of the two is largest

if numel(Pq) ~= NoQuants
    HH = Pq;
    if numel(HH) > NoQuants
        HH = HH(1:NoQuants);
    else
        hh = cell(1,NoQuants);
		hh(1:numel(HH)) = HH(1:numel(HH));
        hh((numel(HH)+1):NoQuants) = HH(1);
		HH = hh;
    end
    Pq = HH;
end

if numel(H_coorArr) ~= NoQuants
    HH = H_coorArr;
    if numel(HH) > NoQuants
        HH = HH(1:NoQuants);
    else
        hh = cell(1,NoQuants);
		hh(1:numel(HH)) = HH(1:numel(HH));
        hh((numel(HH)+1):NoQuants) = HH(1);
		HH = hh;
    end
    H_coorArr = HH;
end

if numel(V_coorArr) ~= NoQuants
    HH = V_coorArr;
    if numel(HH) > NoQuants
        HH = HH(1:NoQuants);
    else
        hh = cell(1,NoQuants);
		hh(1:numel(HH)) = HH(1:numel(HH));
        hh((numel(HH)+1):NoQuants) = HH(1);
		HH = hh;
    end
    V_coorArr = HH;
end

if numel(F_coor_IndArr) ~= NoQuants
    HH = F_coor_IndArr;
    if numel(HH) > NoQuants
        HH = HH(1:NoQuants);
    else
		if isnumeric(F_coor_IndArr)
			hh = zeros(1,NoQuants);
		else
	        hh = cell(1,NoQuants);
		end
		hh(1:numel(HH)) = HH(1:numel(HH));
        hh((numel(HH)+1):NoQuants) = HH(1);
		HH = hh;
    end
    F_coor_IndArr = HH;
	if (Config.IFlag == 1) && (isnumeric(F_coor_IndArr) == true)
		%Ensure once again that F_coor_IndArr is integer if Config.IFlag = 1.
		F_coor_IndArr = int16(F_coor_IndArr);
	end
end


% H_coorArr = Config.H_coor;         % Horizontal Coordinate [x or y]
% V_coorArr = Config.V_coor;          % Vertical Coordinate [y or z]
% F_coor_IndArr = Config.F_coor_Ind; %Index at which third coordinate is fixed


    

View_index = Config.View_index; %Either 2 (2d view) or 3 (3d view)
AvFixedCoord = Config.AvFixedCoord; %Flag for whether to average over fixed coordinate

if (AvFixedCoord == 0) || (AvFixedCoord == 1)
    %Off/ on. Fine.
    if AvFixedCoord == 1
        disp('Note: Averaging over fixed coordinate not recommended for x or y, and not recommended for z with power spectra.')
    end
else
    disp('Incorrect value for AvFixedCoord entered in Configfile.')
    disp('Defaulting to averaging off.')
    AvFixedCoord = 0;
end

Custom_HVLimits = Config.Custom_HVLimits;
CustomHLims = Config.HLims;
CustomVLims = Config.VLims;
isHAllSame = all(strcmp(H_coorArr, H_coorArr{1}));
isVAllSame = all(strcmp(V_coorArr, V_coorArr{1}));
if ((isHAllSame == false) || (isVAllSame == false)) && (Custom_HVLimits == true)
    disp('Cannot use custom horizontal limits when coordinates vary between plots.')
    disp('Turning off.')
    Custom_HVLimits = false;
end
isPqAllSame = all(strcmp(Pq, Pq{1}));
if isnumeric(F_coor_IndArr)
    isFCAllSame = all(F_coor_IndArr == F_coor_IndArr(1));
else
    isFCAllSame = all(strcmp(F_coor_IndArr, F_coor_IndArr{1}));
end


VM = Config.VM; %Video mode (1 -- MP4, 2 -- AVI, 3 -- Save data files)
if isunix && VM == 1
    %Cannot use MP4
    disp('Cannot use MP4s with Unix. Defaulting to AVI.')
    VM = 2;
end
    
PNG_flag = Config.PNG_flag; %Turn PNG saving on/ off
if VM ~= 1 && VM ~= 2 && VM ~= 3
    disp('Invalid video mode option. Aborting.')
    quitprotocol()
    return;
end
if PNG_flag ~= 0 && PNG_flag ~= 1 && PNG_flag ~= 2 
    disp('Invalid PNG saving flag. Aborting.')
    quitprotocol()
    return;
end



Plot_Type = Config.Plot_Type; %Type of plot [surface (1), contour (2), image (3), scatter (4)]
ISFlag = Config.ISFlag;
ISCutoff = Config.ISCutoff;
ISCutoffPC = Config.ISCutoffPC;

Cont_No = Config.ContNo; %Number of contours for when Plot_Type = 2 (contour plots). Size of markers for when Plot_Type = 4 (scatter plots).

FPS = Config.FPS; %Frames per second (FPS) of animated plots. Default value is 30.

%EMF_Flag = Config.EMF_Flag; %Obsolete now

WN_Mode = Config.WN_Mode;

Lin_Dep_Time = Config.Lin_Dep_Time;

Lim_Adaptive = Config.Limit_Adaptation;

if Lim_Adaptive == true
    Cust_Lim = false;  %Default custom limits to false if limit adaptation is turned on.
else
    Cust_Lim = Config.Custom_Limits;
end

Upper_Lim = Config.UpperLim;
Lower_Lim = Config.LowerLim;

if isHAllSame == true && isVAllSame == true && isPqAllSame == true && isFCAllSame == true 
    if Plt_mode ~= 0
        disp('All snapshot plots are identical. Just plotting one.')
    end
    NoQuants = 1;
else
    if Cust_Lim == true
        disp('Warning: Custom limits will be applied to all quantities being plotted. Recommend using adaptive limits instead.')
    end
end

CM = Config.CM; %Colourmap

% Import Summary Data
if isfile(fullfile(DataDirectory, 'summary.nc'))
    Summ = fullfile(DataDirectory, 'summary.nc'); %Summary file
else
    disp('No summary file found.')
    disp('Aborting!')
    quitprotocol()
    return;
end

%Setup Time Vector:
t = ncread(Summ,'time'); %All times from summary data (every 10th step (NDU06) usually)


%Setup Space Vectors:
xmax = ncreadatt(Summ,'/','xmax');
ymax = ncreadatt(Summ,'/','ymax');
zmax = 1;

%Set Dat to be the earliest snapshot file the code can find (this is only
%for the purposes of importing data that applies to all snapshots)
Dat = fullfile(DataDirectory,fileNames{1});
nx = size(ncread(Dat,'U'),1);
ny = size(ncread(Dat,'U'),2);
nz = size(ncread(Dat,'U'),3);
dx = xmax/nx;
dy = ymax/ny;
x = linspace(0,xmax-dx,nx);
y = linspace(0,ymax-dy,ny);
z = linspace(0,zmax,nz);


%Import Parameters:
kappa = ncreadatt(Summ,'/','ck'); %Thermal diffusivity
F = ncreadatt(Summ,'/','f'); %Field strength
m = ncreadatt(Summ,'/','cm'); %Polytropic index
gamma = ncreadatt(Summ,'/','gamma'); %Adiabatic index
Pr = ncreadatt(Summ,'/','sigma'); %Prandtl number
zeta = ncreadatt(Summ,'/','zeta'); %Inverse Roberts number
Ta = ncreadatt(Summ,'/','tayl'); %Taylor number (mid-plane)
theta = ncreadatt(Summ,'/','theta'); %Temperature difference
phi = ncreadatt(Summ,'/','psi'); %Latitude
S = ncreadatt(Summ,'/','S'); %Shear strength
Ra = ((m+1)*(theta^2)/(Pr*kappa*kappa*gamma))*(m + 1 - (m*gamma))*((1 + (0.5*theta))^((2*m) - 1)); %Calculating Rayleigh number from kappa
Q = F/(zeta*Pr*kappa*kappa); %Calculating Chandrasekhar number from F
Ta0 = Ta/(1 + theta/2)^(2*m); %Taylor number (at top)

%Other physical parameters defined in Confgifile.m
b = Config.Shear_b;
BGFT = Config.BGFT;
disp(['Type of Background Used: ',BGFT])
if strcmp(BGFT,'Av') == false %Irrewlevant if using 'Av'
    disp(['For b = ',num2str(b)])
end



Pars = [kappa, F, m, gamma, Pr, zeta, Ta0, theta, phi, S, Ra, Q, b];
Parameters = struct('kappa',kappa,'F',F,'m',m,'gamma',gamma,'Pr',Pr,'zeta',zeta,'Ta0',Ta0,'theta',theta,'phi',phi,'S',S,'Ra',Ra,'Q',Q,'b',b);


EF_Extraction_Setting = Config.EF_Extraction_Setting; %EF extraction on (1)/ off (0)     

NRKDirectoryLat = Config.NRKDirectoryLat; %Latitude settings for NRK data for EF extraction

EFMod_Flag = 1;
if strcmp(NRKDirectoryLat,'Autom')
    %Automaticallly selects the correct data based on latitude
    if (abs(phi - pi/3) < 1e-5 )
        %phi = pi/3 = 60 degrees
        NRKDirectory = fullfile('.',fullfile('NRKData','60Deg'));
    elseif (abs(phi - pi/6) < 1e-5 )
        %phi = pi/6 = 30 degrees
        NRKDirectory = fullfile('.',fullfile('NRKData','30Deg'));
    elseif (abs(phi - 0) < 1e-5 )
        %phi = 0 = 00 degrees
        NRKDirectory = fullfile('.',fullfile('NRKData','00Deg'));
    else
        disp('Corresponding NRK data cannot be found for this latitude.')
        disp('Assuming no NRK data exists to compare with and turning off EF modulation.')
        EFMod_Flag = 0;
    end
elseif strcmp(NRKDirectoryLat,'NoNRK')
    %No NRK data
    NRKDirectory = fullfile('.',fullfile('NRKData','00Deg')); %Defaults to this as it needs to be set to something, though it goes unused.
    EFMod_Flag = 0;
else
    NRKDirectory = fullfile('.',fullfile('NRKData',NRKDirectoryLat)); %Directory for NRK data for EF extraction
end



if RTFlag == true
    EFSnapTime = Config.EFSnapNo; %Snapshot time for EF extraction
    [EFSnapTime_Actual, EFSnapNo_i] = min(abs(ones(size(SnapNumbers)).*EFSnapTime - STArray(2,:)));
    EFSnapNo = STArray(1,EFSnapNo_i);
else
    EFSnapNo = Config.EFSnapNo; %Snapshot number for EF extraction
end

if EF_Extraction_Setting == 1
    if ~exist(NRKDirectory, 'dir')
        disp("Can't find NRK data directory.")
        disp("Disabling EF extraction.")
        EF_Extraction_Setting = 0;
        EF_Flag = 0;
    else
        EF_Flag = 1;
    end
elseif EF_Extraction_Setting == 2
    EF_Flag = 2;
else
    EF_Flag = 0;
end



%Import Time Series Data:
EK = ncread(Summ,'kenergy'); %Kinetic energy
EM = ncread(Summ,'menergy'); %Magnetic energy
EM_Renorm = 2.*EM./(F*xmax*ymax*zmax); %Renormalised magnetic energy
Nuss = ncread(Summ,'nusselt'); %Nusselt number

umax = ncread(Summ,'umax'); %umax
umin = ncread(Summ,'umin'); %umin
vmax = ncread(Summ,'vmax'); %vmax
vmin = ncread(Summ,'vmin'); %vmin
wmax = ncread(Summ,'wmax'); %wmax
wmin = ncread(Summ,'wmin'); %wmin
bxmax = ncread(Summ,'bxmax'); %bxmax
bxmin = ncread(Summ,'bxmin'); %bxmin
bymax = ncread(Summ,'bymax'); %bymax
bymin = ncread(Summ,'bymin'); %bymin
bzmax = ncread(Summ,'bzmax'); %bzmax
bzmin = ncread(Summ,'bzmin'); %bzmin
%END OF SETUP, START OF MAIN CODE------------------------------------------




%Begin Time Series Plotting:
if AllTSOff == true
    %Don't plot any time series
else
    disp('Beginning time series plotting.')
    if E0Flag ~= 0
        if E0Flag == 1
            %Assume static background
            disp('Calculating equilibrium energies assuming a static background.')
            disp(['Background state obtained using horizontal averages of data at time ',num2str(ncread(Dat,'time'))])
            %Calculate equilibrium energies      
            [U0,A0,C0,rho0,T0] = BG(Parameters,'Av',x,y,z,ncread(Dat,'time'),Dat); %Background State Functions (Based on the Dat used above; it should make little difference which Dat we use though as it uses 'Av' regardless [unless the background state is varying, in which case this is meaningless and E0Flag should be set to 2])
            EK0 = Calc.MVInt(0.5.*rho0.*(U0).^2,x,y,z); %Equilibrium kinetic energy
            EM0 = Calc.MVInt(0.5*F.*(A0.^2 + C0.^2),x,y,z); %Equilibrium kinetic energy

            format long %Sets formatting to long for numbers being written to screen

            disp('Equilibrium Energies Are:')
            disp(['Kinetic: ', num2str(EK0, '%.8e')])
            disp(['Magnetic: ', num2str(EM0, '%.8e')])

            EK0_t = EK0.*ones(size(EK));
            EM0_t = EM0.*ones(size(EM));
            tv = t;
        elseif E0Flag == 2
            %Assume time-dependent background state
            disp('Calculating equilibrium energies assuming a time-dependent background.')
            EK0_t = zeros(size(SnapsVec));
            EM0_t = zeros(size(SnapsVec));
            tv = zeros(size(SnapsVec));
            for i = 1:length(SnapsVec)
                j = SnapsVec(i);
                if j < 10
                    Dat = fullfile(DataDirectory,['T16_00',num2str(j),'.nc']);
                elseif j < 100
                    Dat = fullfile(DataDirectory,['T16_0',num2str(j),'.nc']);
                else
                    Dat = fullfile(DataDirectory,['T16_',num2str(j),'.nc']);
                end
                [U0,A0,C0,rho0,T0] = BG(Parameters,'Av',x,y,z,ncread(Dat,'time'),Dat);
                EK0_t(i) = Calc.MVInt(0.5.*rho0.*(U0.^2),x,y,z);
                EM0_t(i) = Calc.MVInt((0.5*F).*(A0.^2 + C0.^2),x,y,z);
                tv(i) = ncread(Dat,'time');
            end
        end           
        if EK_flag == 1
            figure
            plot(t,EK,'DisplayName','$E_{K}(t)$')
            hold on
            plot(tv,EK0_t,'DisplayName','Equilibrium $E_{K}$','LineStyle','--');
            hold off
            %TSDatScale doesn't apply here for now (30th April 2026).
            xlabel('$t$','Interpreter','latex');
            ylabel('$E_{K}$','Interpreter','latex');
            legend('Interpreter','latex');
            fname = fullfile(SaveDirectory,'EK.fig');
            savefig(fname)
            if PNG_flag == 1
                exportgraphics(gcf, fullfile(SaveDirectory, 'EK.png'), 'Resolution', 300);  % High-quality PNG
            elseif PNG_flag == 2
                EKPD.t = t;
                EKPD.tv = tv;
                EKPD.EK = EK; EKPD.EK_DisplayName = '$E_{K}(t)$'; EKPD.EK_LineStyle = '-';
                EKPD.EK0_t = EK0_t; EKPD.EK0_DisplayName = 'Equilibrium $E_{K}$'; EKPD.EK0_LineStyle = '--';
                EKPD.ylabel = '$E_{K}$';
                EKPD.ylabel = '$t$';
                EKPD.Interpreter = 'latex';
                save(fullfile(SaveDirectory, 'EK.mat'), '-struct', 'EKPD', '-v7.3');
            end
        end

        if EM_flag == 1
            figure
            plot(t,EM,'DisplayName','$E_{M}(t)$')
            hold on
            plot(tv,EM0_t,'DisplayName','Equilibrium $E_{M}$','LineStyle','--');
            hold off
            %TSDatScale doesn't apply here for now (30th April 2026).
            xlabel('$t$','Interpreter','latex');
            ylabel('$E_{M}$','Interpreter','latex');
            legend('Interpreter','latex');
            fname = fullfile(SaveDirectory,'EM.fig');
            savefig(fname)
            if PNG_flag == 1
                exportgraphics(gcf, fullfile(SaveDirectory, 'EM.png'), 'Resolution', 300);  % High-quality PNG
            elseif PNG_flag == 2
                EMPD.t = t;
                EMPD.tv = tv;
                EMPD.EM = EM; EMPD.EM_DisplayName = '$E_{M}(t)$'; EMPD.EM_LineStyle = '-';
                EMPD.EM0_t = EK0_t; EMPD.EM0_DisplayName = 'Equilibrium $E_{M}$'; EMPD.EM0_LineStyle = '--';
                EMPD.ylabel = '$E_{M}$';
                EMPD.ylabel = '$t$';
                EMPD.Interpreter = 'latex';
                save(fullfile(SaveDirectory, 'EM.mat'), '-struct', 'EMPD', '-v7.3');
            end     
        end
    else
        TSPlot(EK_flag,'EK','$t$','$E_{K}$',t,EK,SaveDirectory,PNG_flag,TSDatScale);
        TSPlot(EM_flag,'EM','$t$','$E_{M}$',t,EM,SaveDirectory,PNG_flag,TSDatScale);
    end
    TSPlot(EM_Renorm_flag,'EM_Renorm','$t$','$2E_{M}/(FV)$',t,EM_Renorm,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(Nuss_flag,'Nu','$t$','$Nu$',t,Nuss,SaveDirectory,PNG_flag,TSDatScale);
    
    


    TSPlot(umax_flag,'umax','$t$','$max(u_x)$',t,umax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(umin_flag,'umin','$t$','$min(u_x)$',t,umin,SaveDirectory,PNG_flag,TSDatScale);
    

    TSPlot(vmax_flag,'vmax','$t$','$max(u_y)$',t,vmax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(vmin_flag,'vmin','$t$','$min(u_y)$',t,vmin,SaveDirectory,PNG_flag,TSDatScale);
    
    TSPlot(wmax_flag,'wmax','$t$','$max(u_z)$',t,wmax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(wmin_flag,'wmin','$t$','$min(u_z)$',t,wmin,SaveDirectory,PNG_flag,TSDatScale);
    

    TSPlot(bxmax_flag,'bxmax','$t$','$max(B_x)$',t,bxmax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(bxmin_flag,'bxmin','$t$','$min(B_x)$',t,bxmin,SaveDirectory,PNG_flag,TSDatScale);
    

    TSPlot(bymax_flag,'bymax','$t$','$max(B_y)$',t,bymax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(bymin_flag,'bymin','$t$','$min(B_y)$',t,bymin,SaveDirectory,PNG_flag,TSDatScale);
    

    TSPlot(bzmax_flag,'bzmax','$t$','$max(B_z)$',t,bzmax,SaveDirectory,PNG_flag,TSDatScale);
    TSPlot(bzmin_flag,'bzmin','$t$','$min(B_z)$',t,bzmin,SaveDirectory,PNG_flag,TSDatScale);
end    

%% Custom Time Series:
if Cust_TS_Flag > 0
    if Cust_Lim == true && Config.Norm_Flag == true
        disp('Warning: Custom vertical limits turned on at the same time as normalisation. Recommend using adaptive limits or account for one limit being unity.')
    end
    for ip = 1:size(Config.CTSPreset,2)
        %Establish data scale
        TSPresetFlag = Config.CTSPreset(1,ip);
        if iscell(Config.CTSDS) == true 
            if size(Config.CTSPreset,2) == size(Config.CTSDS,2)
                CTSDatScale = Config.CTSDS{1,ip};
            else
                disp('Custom TS data scale array does not match the number of desired time series plots. Defaulting to first entry in array for all plots.')
                CTSDatScale = Config.CTSDS{1,1};
            end
        else
            %Only one value has been provided (and it is not a cell) so use that for all plots
            CTSDatScale = Config.CTSDS;
        end
        if strcmp(CTSDatScale,'linear') == false && strcmp(CTSDatScale,'log') == false && strcmp(CTSDatScale,'log-log') == false 
            disp('Incorrect value entered for custom time series data scale. Defaulting to linear')
            CTSDatScale = 'linear';
        end
        
    
        if Cust_TS_Flag == 1 || Cust_TS_Flag == 2
            disp('Beginning custom time series calculation.')
            [tvec,CustTS,cust_plt_name,cust_plt_title,SC] = CustTS_Calc(DataDirectory,SnapsVec,@TSfunc,Parameters,x,y,z,BGFT,TSPresetFlag);
            if size(CustTS,1) == 1
                %Function of time only
                TSPlot(1,cust_plt_name,'$t$',cust_plt_title,tvec,CustTS,SaveDirectory,PNG_flag,CTSDatScale);
                if Cust_TS_Flag == 2
                    %Find time derivative:
                    dTdt = dt(CustTS,tvec,0);
                    figure
                    plot(tvec(1:end-1),dTdt(1:end-1))   %Only plots up to last point as time derivative is unknown for last point since a forward finite difference scheme is used to calculate d/dt.
                    xlabel('$t$','Interpreter','latex')
                    ylabel(['$\frac{d}{dt}$ ',cust_plt_title],'Interpreter','latex')
                    fname = fullfile(SaveDirectory,[cust_plt_name,'_TimeDerivative.fig']);
                    savefig(fname)
                    if PNG_flag == 1
	                    exportgraphics(gcf, fullfile(SaveDirectory, [cust_plt_name,'_TimeDerivative.png']), 'Resolution', 300);  % High-quality PNG
                    elseif PNG_flag == 2
                        %Saving raw data unavailable for CustTS deriv plots (as of 30th April 2026).
                    end
                end
        
                %Time Average:
                if length(tvec) - 1 > 0
                 TAv = TimeAv(CustTS,tvec,tvec(1),tvec(end-1));
                    disp('Time Average:')
                    disp(TAv)
                else
                    %Can't do time averaging as last time point is inaccurate so we
                    %always skip it.
                    disp('Not enough points for time averaging.')
                end
        
            else
                %Determine vertical (i.e. spatial) coordinate data
                if strcmp(SC,'x')
                    VD = x;
                    vlab = '$x$';
                elseif strcmp(SC,'y')
                    VD = y;
                    vlab = '$y$';
                elseif strcmp(SC,'z')
                    VD = z;
                    vlab = '$z$';
                else
                    disp('Cannot produce a 2D plot with 1D time series data. Aborting.')
                    quitprotocol()
                end
        
                if size(CustTS,2) == 1  %This occurs when SnapsVec is set to be something like [N:1:N], such that we only plot snapshot N
                    %1D function of space only, at a fixed time determined by
                    %whatever N is
                    TSPlot(1,cust_plt_name,vlab,cust_plt_title,VD,CustTS,SaveDirectory,PNG_flag,CTSDatScale);
                else
        
                    %Function of one spatial coordinate and time
                    %Snapshot plotting type applies here too.

                    %Determine data limits (same settings as those that apply
                    %to snapshot plotting zlimits)
                    if Cust_Lim == true
                        dlim_max = Upper_Lim;
                        dlim_min = Lower_Lim;
                    else
                        dlim_max = max(CustTS(:));
                        dlim_min = min(CustTS(:));
                    end
         
                    if Plot_Type == 1
                        %Surface plot
                        ctsplt = SPPlot(CM,CustTS,tvec,VD,'$t$',vlab,cust_plt_title,cust_plt_name,SaveDirectory,1,View_index,PNG_flag,[tvec(1),tvec(end)],[VD(1),VD(end)],[dlim_min,dlim_max],[dlim_min,dlim_max],CTSDatScale);
                    elseif Plot_Type == 2
                        %Contour plot
                        ctsplt = CPPlot(CM,CustTS,tvec,VD,'$t$',vlab,cust_plt_title,cust_plt_name,SaveDirectory,1,Cont_No,PNG_flag,[tvec(1),tvec(end)],[VD(1),VD(end)],[dlim_min,dlim_max],CTSDatScale);
                    elseif Plot_Type == 3
                        %Image plot
                        ctsplt = IPPlot(CM,CustTS,tvec,VD,'$t$',vlab,cust_plt_title,cust_plt_name,SaveDirectory,1,PNG_flag,[tvec(1),tvec(end)],[VD(1),VD(end)],[dlim_min,dlim_max],CTSDatScale);
                    end
                end
            end
        end
        
        if Cust_TS_Flag == 3
            disp('Beginning custom time series calculation.')
            %Plot individual lines for various t on a single 1D plot
            [tvec,CustTS,cust_plt_name,cust_plt_title,SC] = CustTS_Calc(DataDirectory,SnapsVec,@TSfunc,Parameters,x,y,z,BGFT,TSPresetFlag);
            if size(CustTS,1) > 1
		        if strcmp(SC,'x')
			        VD = x;
			        vlab = '$x$';
		        elseif strcmp(SC,'y')
			        VD = y;
			        vlab = '$y$';
		        elseif strcmp(SC,'z')
			        VD = z;
			        vlab = '$z$';
		        end
		        figure
		        hold on
		        if length(tvec) > 50 %50 is the upper limit for a legend
			        intvl = ceil((length(tvec))/50);
		        else
			        intvl = 1;
		        end
                for i = 1:intvl:length(tvec)
			        dn = ['$t = $ ',num2str(tvec(i))];
			        plot(VD,CustTS(:,i),'DisplayName',dn)
                end
                switch CTSDatScale
                    case 'log-log'
                        set(gca,'YScale','log','XScale','log')
        		        xlabel(['$\log_{10}$ ',vlab],"Interpreter","latex")
            	        ylabel(['$\log_{10}$ ',cust_plt_title],"Interpreter","latex")
		                legend('Interpreter','latex')
		                fname = [cust_plt_name,'_loglogplt'];
                    case 'log'
                        set(gca,'YScale','log')
        		        xlabel(vlab,"Interpreter","latex")
            	        ylabel(['$\log_{10}$ ',cust_plt_title],"Interpreter","latex")
		                legend('Interpreter','latex')
		                fname = [cust_plt_name,'_logplt'];            
                    case 'linear'
                        %Default so do nothing new                    
                        set(gca,'YScale','linear')
        		        xlabel(vlab,"Interpreter","latex")
            	        ylabel(cust_plt_title,"Interpreter","latex")
		                legend('Interpreter','latex')
		                fname = cust_plt_name;
                end
		        hold off
		        savefig(fullfile(SaveDirectory,[fname,'.fig']));
                if PNG_flag == 1
                    exportgraphics(gcf, fullfile(SaveDirectory,[fname,'.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    %Saving raw data unavailable for Cust_TS_Flag = 3 (as of 30th April 2026).
                end
            else
                disp('Cust_TS_Flag = 3 cannot be used for 1D plots of a variable against time only.')
            end
        end
    end
end

%% Snapshot Plotting:
Limit_Tol = Config.Limit_Tol;   %Extra tolerance on zlim bounds to add a little more space around boundaries. 
if ISFlag > 0
    Plot_Type = 5;
end
if Plt_mode > 0
    %Snapshot plotting is turned on in some form.
	disp('Total of ',num2str(NoQuants),' Quantities Being Plotted:')
	disp('Beginning Snapshot Plotting')
    for ip = 1:NoQuants
		disp(['Plotting Quantity: ',num2str(ip),': ',Pq{ip}])
		disp(['Function of: ', H_coorArr{ip},' and ', V_coorArr{ip}])
		CoordsList = {'x', 'y', 'z'};
		if ismember({H_coorArr{ip}, V_coorArr{ip}},CoordsList) == true
			OtherCoord = coords{~ismember(CoordsList, {H_coorArr{ip}, V_coorArr{ip}})};
		else
			%Probably using coordinates besides x and y (i.e. wavenumbers)
			%Assume other coordinate is z
			OtherCoord = CoordsList{3}; %z
		end
		if AvFixedCoord == 1
			disp(['Averaging over ',OtherCoord])
		else
			if isnumeric(F_coor_IndArr(ip))
				if Config.IFlag == 1
					disp([OtherCoord,' fixed to value at array index ',num2str(int16(F_coor_IndArr(ip)))])
				else
					disp([OtherCoord,' fixed to value ',num2str((F_coor_IndArr(ip)))])
				end
			else
				disp([OtherCoord,' fixed to ',F_coor_IndArr{ip},' of array'])
			end
		end
		disp('---------')
		
        Plt_quantity = Pq{ip}; H_coor = H_coorArr{ip}; V_coor = V_coorArr{ip}; 
        if CoorCheck(H_coor,V_coor) == 1
            quitprotocol();
            return;
        end
        
        if isnumeric(F_coor_IndArr)
            F_coor_Ind = F_coor_IndArr(ip);
        else
            F_coor_Ind = F_coor_IndArr{ip};
        end
        if strcmp(Plt_quantity,'ps') && ISFlag > 0
            disp('Cannot use isosurfaces for power spectrum. Aborting.')
            quitprotocol()
            break;
        end
        if Plt_mode == 1 || Plt_mode == 3
            %Single snapshot mode
                disp('Plotting single snapshot')
                i = Mode1_snapno;
                pdat = pltdat(BGFT,i,DataDirectory,Pars,char(Plt_quantity),H_coor,V_coor,F_coor_Ind,AvFixedCoord,x,y,z,ISFlag,Config.WNUnitMode,Config.Norm_Flag);
                if pdat.AbFlag == 1
                    quitprotocol()
                    break;
                end
                if Cust_Lim == true
                    zlim_max = Upper_Lim;
                    zlim_min = Lower_Lim;
                elseif ISFlag > 0
                    zlim_max = max(pdat.func(:));
                    zlim_min = min(pdat.func(:));
                else
                    zlim_max = max(pdat.f(:));
                    zlim_min = min(pdat.f(:));
                end
                
                if Custom_HVLimits == true
                    HLims = CustomHLims;
                    VLims = CustomVLims;
                else
                    HLims = [pdat.Hdat(1),pdat.Hdat(end)];
                    VLims = [pdat.Vdat(1),pdat.Vdat(end)];
                end

                if pdat.PSFlag == 1
					if Custom_HVLimits == true
						if Config.WNUnitMode == 1
							HLims = CustomHLims./pi; VLims = CustomVLims./pi;
						elseif Config.WNUnitMode == 2
							disp('Cannot use custom horizontal limits with wavelength axes.')
						    HLims = [min(pdat.Hdat(:)),max(pdat.Hdat(:))];
						    VLims = [min(pdat.Vdat(:)),max(pdat.Vdat(:))];
						else
							HLims = CustomHLims; VLims = CustomVLims;
						end
						
					end
                    if Config.WNUnitMode == 2
						HLims = [min(pdat.Hdat(:)),max(pdat.Hdat(:))];
						VLims = [min(pdat.Vdat(:)),max(pdat.Vdat(:))];
                    end
                    Plot_TypeBackup = Plot_Type; %Backup Plot_Type setting to revert it after this step
                    if Config.WNUnitMode == 2 && Config.PSPlot_Type ~= 4
                        disp('Cannot use wavelength scaling with any other PS plot type than scatter plots (i.e. PSPlotType = 4). Defaulting to scatter plots.');
                        PSPlot_Type = 4;
                    else
                        PSPlot_Type = Config.PSPlot_Type;
                    end
                    Plot_Type = PSPlot_Type;
                end
        
                if Plot_Type == 1
                    %Surface plot
                    if zlim_min < 0
                        zlim_min_buffer = (1 + Limit_Tol)*zlim_min;
                    elseif zlim_min >= 0
                        zlim_min_buffer = (1 - Limit_Tol)*zlim_min;
                    end
                    if zlim_max > 0
                        zlim_max_buffer = (1 + Limit_Tol)*zlim_max;
                    elseif zlim_max <= 0
                        zlim_max_buffer = (1 - Limit_Tol)*zlim_max;
                    end
                    h = SPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,View_index,PNG_flag,HLims,VLims,[zlim_min_buffer,zlim_max_buffer],[zlim_min,zlim_max],SSDatScale);
                elseif Plot_Type == 2
                    %Contour plot
                    figure;
                    h = CPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
                elseif Plot_Type == 3
                    %Image plot
                    figure
                    h = IPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
                elseif Plot_Type == 4
                    %Scatter plot (power spectrum only)
                    figure
                    h = ScPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
                    Plot_Type = Plot_TypeBackup; %Revert Plot_Type now that power spectrum has been produced
                elseif Plot_Type == 5
                    %Isosurface plot
                    figure
                    h = ISPPlot(ISCutoff,ISCutoffPC,CM,pdat.func,x,y,z,pdat.xlab,pdat.ylab,pdat.zlab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,[zlim_min,zlim_max],View_index,ISFlag);
                end
        
            
                % Write Note.txt in SaveDirectory
                noteFile = fullfile(SaveDirectory, 'Note.txt');
                t_max = max(t);
                timestamp = datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss');
            
                fid = fopen(noteFile, 'w');
                fprintf(fid, 'Plots created with data up to t = %.3f at %s\n', t_max, char(timestamp));
                fclose(fid);
        end

        if Plt_mode == 2 || Plt_mode == 3
            disp('Composing snapshot movie')
			pmbk = Plt_mode;
			if Plt_mode == 3
				%All single figure plotting is done (for this quantity at least), so we switch to Plt_mode = 2 for now and then revert back via pmbk once the run is complete for this quantity
				Plt_mode = 2;
			end
				
            i = Min_snapno; %Assuming we start at first snapshot.
            pdat = pltdat(BGFT,i,DataDirectory,Pars,char(Plt_quantity),H_coor,V_coor,F_coor_Ind,AvFixedCoord,x,y,z,ISFlag,Config.WNUnitMode,Config.Norm_Flag);

            if pdat.AbFlag == 1
                quitprotocol()
                %If aborted, then skip over this step.
                return;
            end
            if Cust_Lim == true
                zlim_max = Upper_Lim;
                zlim_min = Lower_Lim;
            elseif ISFlag > 0
                zlim_max = max(pdat.func(:));
                zlim_min = min(pdat.func(:));
            else
                zlim_max = max(pdat.f(:));
                zlim_min = min(pdat.f(:));
            end
            
			if Custom_HVLimits == true
				HLims = CustomHLims;
				VLims = CustomVLims;
			else
				HLims = [pdat.Hdat(1),pdat.Hdat(end)];
				VLims = [pdat.Vdat(1),pdat.Vdat(end)];
			end
	
            if pdat.PSFlag == 1
				if Custom_HVLimits == true
					if Config.WNUnitMode == 1
						HLims = CustomHLims./pi; VLims = CustomVLims./pi;
					elseif Config.WNUnitMode == 2
						disp('Cannot use custom horizontal limits with wavelength axes.')
					    HLims = [min(pdat.Hdat(:)),max(pdat.Hdat(:))];
					    VLims = [min(pdat.Vdat(:)),max(pdat.Vdat(:))];
					else
						HLims = CustomHLims; VLims = CustomVLims;
					end
					
				end
                if Config.WNUnitMode == 2
					HLims = [min(pdat.Hdat(:)),max(pdat.Hdat(:))];
					VLims = [min(pdat.Vdat(:)),max(pdat.Vdat(:))];
                end
                Plot_TypeBackup = Plot_Type; %Backup Plot_Type setting to revert it after this step
                if Config.WNUnitMode == 2 && Config.PSPlot_Type ~= 4
                    disp('Cannot use wavelength scaling with any other PS plot type than scatter plots (i.e. PSPlotType = 4). Defaulting to scatter plots.');
                    PSPlot_Type = 4;
                else
                    PSPlot_Type = Config.PSPlot_Type;
                end
                Plot_Type = PSPlot_Type;
            end
        
            %Multi-snapshot animation mode
            if VM == 3
                %Writing individual frames as images
                disp('Writing individual movie frames as single images/ data files. Do not use for large numbers of snapshots.')
                SnapFigDir = fullfile(SaveDirectory,[pdat.pltname,'_Frames']);
                if exist(SnapFigDir,'dir')
                    disp([SnapFigDir,' already exists. Deleting it and producing a new one.'])
                    % Delete folder and all its contents
                    rmdir(SnapFigDir, 's'); 
                end
                mkdir(fullfile(SaveDirectory,[pdat.pltname,'_Frames']));
                Frm = 1;
            else
                if VM == 1
                    fname = fullfile(SaveDirectory,[pdat.pltname,'.mp4']);
                    v = VideoWriter(fname, 'MPEG-4');    
                elseif VM == 2
                    fname = fullfile(SaveDirectory,[pdat.pltname,'.avi']);
                    v = VideoWriter(fname, 'Motion JPEG AVI');
                end
                v.FrameRate = FPS;
                open(v)
            end
        
        
            if Plot_Type == 1
                %Surface plot
                if zlim_min < 0
                    zlim_min_buffer = (1 + Limit_Tol)*zlim_min;
                elseif zlim_min >= 0
                    zlim_min_buffer = (1 - Limit_Tol)*zlim_min;
                end
                if zlim_max > 0
                    zlim_max_buffer = (1 + Limit_Tol)*zlim_max;
                elseif zlim_max <= 0
                    zlim_max_buffer = (1 - Limit_Tol)*zlim_max;
                end
                h = SPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,View_index,PNG_flag,HLims,VLims,[zlim_min_buffer,zlim_max_buffer],[zlim_min,zlim_max],SSDatScale);
            elseif Plot_Type == 2
                %Contour plot
                figure;
                h = CPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
            elseif Plot_Type == 3
                %Image plot
                figure;
                h = IPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
            elseif Plot_Type == 4
                %Scatter plot (power spectrum only)
                figure
                h = ScPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
            elseif Plot_Type == 5
                %Isosurface plot
                figure
                h = ISPPlot(ISCutoff,ISCutoffPC,CM,pdat.func,x,y,z,pdat.xlab,pdat.ylab,pdat.zlab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,[zlim_min,zlim_max],View_index,ISFlag);
            end
        
            drawnow                 % Update plot
            if VM ~= 3
                frame = getframe(gcf);
                writeVideo(v, frame);
            end
        
            for i = SnapsVec(2:end)
                pdat = pltdat(BGFT,i,DataDirectory,Pars,char(Plt_quantity),H_coor,V_coor,F_coor_Ind,AvFixedCoord,x,y,z,ISFlag,Config.WNUnitMode,Config.Norm_Flag);
                if pdat.AbFlag == 1
                    quitprotocol()
                    break;
                end
                D = pdat.f;
                if Plot_Type == 1
                    set(h, 'ZData', D);  % Update surface data0    
                    title(pdat.ttle,'Interpreter','latex')
                    if Lim_Adaptive == true
                        zlim_max = max(D(:));
                        zlim_min = min(D(:));
                    end
                    if zlim_min < 0
                        zlim_min_buffer = (1 + Limit_Tol)*zlim_min;
                    elseif zlim_min > 0
                        zlim_min_buffer = (1 - Limit_Tol)*zlim_min;
                    end
                    if zlim_max > 0
                        zlim_max_buffer = (1 + Limit_Tol)*zlim_max;
                    elseif zlim_max < 0
                        zlim_max_buffer = (1 - Limit_Tol)*zlim_max;
                    end
                    zlim([zlim_min_buffer,zlim_max_buffer])
                    clim([zlim_min,zlim_max])
                elseif Plot_Type == 2
                    if Lim_Adaptive == true
                        zlim_max = max(D(:));
                        zlim_min = min(D(:));
                    end
                    h = CPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
                elseif Plot_Type == 3
                    if Lim_Adaptive == true
                        zlim_max = max(D(:));
                        zlim_min = min(D(:));
                    end
                    h = IPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);
                elseif Plot_Type == 4
                    if Lim_Adaptive == true
                        zlim_max = max(D(:));
                        zlim_min = min(D(:));
                    end
                    h = ScPPlot(CM,pdat.f,pdat.Hdat,pdat.Vdat,pdat.xlab,pdat.ylab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,[zlim_min,zlim_max],SSDatScale);          
                elseif Plot_Type == 5
                    if Lim_Adaptive == true
                        zlim_max = max(pdat.func(:));
                        zlim_min = min(pdat.func(:));
                    end
                    %We need to increase efficiency for these modes as
                    %they are quite taxing
                    j = find(SnapsVec == i); %Make it so that it only updates the figures that it plans to save as a means of increasing efficiency for these movies
                    if mod(j,FPS) == 0 
                        close(gcf)
                        figure
                        h = ISPPlot(ISCutoff,ISCutoffPC,CM,pdat.func,x,y,z,pdat.xlab,pdat.ylab,pdat.zlab,pdat.ttle,pdat.pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,[zlim_min,zlim_max],View_index,ISFlag);
                    end

                end
            
                drawnow                 % Update plot

                if VM == 3
                    j = find(SnapsVec == i);
                    if mod(j,FPS) == 0
                        fname = fullfile(SnapFigDir,[string(pdat.pltname) + "_Fr" + Frm + '_Snap' + num2str(i) + ".fig"]);
                        savefig(fname) %Save as .fig file
                        if PNG_flag == 1
	                        %Save as .png file too
                            exportgraphics(gcf, fullfile(SnapFigDir,[string(pdat.pltname) + "_Fr" + Frm + '_Snap' + num2str(i) + ".png"]), 'Resolution', 300);  % High-quality PNG
                        elseif PNG_flag == 2
                            %Save as .mat file too
                            MovPD.pdat = pdat;
                            MovPD.Plt_mode = Plt_mode;
                            MovPD.Cont_No = Cont_No;
                            MovPD.HLims = HLims;
                            MovPD.VLims = VLims;
                            MovPD.zlim_min = zlim_min; PD.zlim_max = zlim_max;
                            MovPD.SSDatScale = SSDatScale;
                            MovPD.CLims = [zlim_min,zlim_max];
                            MovPD.Limit_Tol = Limit_Tol;
                            MovPD.View_index = View_index;
                            MovPD.ReplotFunc = 'Mov';
                            save(fullfile(SnapFigDir,[string(pdat.pltname) + "_Fr" + Frm + '_Snap' + num2str(i) + ".mat"]), '-struct', 'MovPD', '-v7.3'); 
                        end
                        Frm = Frm + 1; %Increment frame number
                    end
                else
                    frame = getframe(gcf);
                    writeVideo(v, frame);
                end
        
            end
            
            if VM ~= 3
                close(v)
            end
        
            if Plot_Type == 4
                Plot_Type = Plot_TypeBackup; %Revert
            end
        
            % Write Note.txt in SaveDirectory
            noteFile = fullfile(SaveDirectory, 'Note.txt');
            t_max = max(t);
            timestamp = datetime('now', 'Format', 'yyyy-MM-dd HH:mm:ss');
        
            fid = fopen(noteFile, 'w');
            fprintf(fid, 'Plots created with data up to t = %.3f at %s\n', t_max, char(timestamp));
            fclose(fid);
            
			if pmbk == 3
				%Revert Plot_mode back to 3 having completed the movie run for this quantity
				Plt_mode = 3;
			end
        end
        if ismember(Plt_mode,[0,1,2,3]) == false
            disp('Incorrect input for plot mode. Aborting.')
            quitprotocol()
        end
    end
end



%% EF Extraction
if EF_Flag == 1
    disp('Beginning eigenfunction and eigenvalue extraction.')
    EF_Ex(DataDirectory,SaveDirectory,NRKDirectory,EFSnapNo,SnapsVec,1,WN_Mode,Lin_Dep_Time,EFMod_Flag);
elseif EF_Flag == 2
    disp('Beginning dispersion relation extraction.')
    EFGen = Config.EFGen;
    PSAmp = Config.PSAmp;
    DRCalc(DataDirectory,SaveDirectory,EFSnapNo,SnapsVec,1,Lin_Dep_Time,CM,Parameters,EFGen,BGFT,PSAmp)
end


% %% EMF Extraction
%Obsolete now!!! (As of 16th April 2026)
% if EMF_Flag == 0
%     %Do nothing
% else
%     disp('Beginning EMF calculation.')
%     EMF_Ex(DataDirectory,SaveDirectory,EFSnapNo,SnapsVec,1,Cont_No,EMF_Flag,Parameters,BGFT);
% end


%% 3D Flow Tracer Particle Animation

StreamFlag = Config.StreamFlag;

if StreamFlag == 1 || StreamFlag == 2
    disp('Beginning 3D streamline plotting.')
    if StreamFlag == 1
        disp('Plotting flow.')
    elseif StreamFlag == 2
        disp('Plotting field.')
    end
        
    fxFlag = Config.StreamDims(1); fyFlag = Config.StreamDims(2); fzFlag = Config.StreamDims(3);
    Tagx = '';Tagy = '';Tagz='';
    if fxFlag == 0
        Tagx = 'No_x_Component_';
    elseif fxFlag == 0.5
        Tagx = '_x_Perturbation_';
    end
    if fyFlag == 0
        Tagy = '_No_y_Component_';
    else
        fyFlag = 1; %Safety measure to ensure that it can never actually be 0.5 or any other number
    end
    if fzFlag == 0
        Tagz = '_No_z_Component_';
    elseif fzFlag == 0.5 && StreamFlag == 2
        Tagz = '_z_Perturbation_';
    end
    
    if fxFlag + fyFlag + fzFlag ~= 3
        Tag = [Tagx,Tagy,Tagz];
    else
        Tag = '';
    end
    

    % Video Setup
    if StreamFlag == 1; fn0 = 'Flow'; elseif StreamFlag == 2; fn0 = 'Field'; end
    if VM == 3
        %Writing individual frames as images
        mkdir(fullfile(SaveDirectory,[fn0,Tag,'_Frames']));
        SnapFigDir = fullfile(SaveDirectory,[fn0,Tag,'_Frames']);
        Frm = 1;
    else
        if VM == 1
            fname = fullfile(SaveDirectory,[fn0,Tag,'.mp4']);
            v = VideoWriter(fname, 'MPEG-4');    
        elseif VM == 2
            fname = fullfile(SaveDirectory,[fn0,Tag,'.avi']);
            v = VideoWriter(fname, 'Motion JPEG AVI');
        end
        v.FrameRate = FPS;
        open(v)
    end

    nS = Config.NS;   % seeds per dimension
    [sx, sy, sz] = ndgrid(linspace(0,max(x),nS), linspace(0,max(y),nS), linspace(0,max(z),nS));
    sx = sx(:); sy = sy(:); sz = sz(:);

    % Plot Setup
    fig = figure; hold on; grid on; %view([-36,15]);
    view(Config.StreamView);
    if Custom_HVLimits == true
        axis([CustomHLims CustomVLims 0 zmax]);
    else
        axis([0 xmax 0 ymax 0 zmax]);
    end
    set(gca,'ZDir','reverse')

    xlabel('$x$', 'Interpreter', 'latex');
    ylabel('$y$', 'Interpreter', 'latex');
    zlabel('$z$', 'Interpreter', 'latex');
    
    if StreamFlag == 1
        if fxFlag == 1; fxName = 'u_x'; elseif fxFlag == 0.5; fxName = '\delta u_x'; else; fxName = '0';end
        if fyFlag == 1; fyName = 'u_y'; else; fyName = '0';end
        if fzFlag == 0.5; fzFlag = 1; end %Safety measure as we cannot have fzFlag = 0.5 for the flow. A safety measure of fyFlag is imposed earlier
        if fzFlag == 1; fzName = 'u_z'; else; fzName = '0';end       
        pttl = ['$\mathbf{u} = (',fxName,',',fyName,',',fzName,')$ 3D Streamlines'];
    elseif StreamFlag == 2
        if fxFlag == 1; fxName = 'B_x'; elseif fxFlag == 0.5; fxName = '\delta B_x'; else; fxName = '0';end
        if fyFlag == 1; fyName = 'B_y'; else; fyName = '0';end
        if fzFlag == 1; fzName = 'B_z'; elseif fzFlag == 0.5; fzName = '\delta B_z'; else; fzName = '0';end     
        pttl = ['$\mathbf{B} = (',fxName,',',fyName,',',fzName,')$ 3D Streamlines'];
    end


    t_handle = title([pttl,': $t = 0$'], 'Interpreter', 'latex');
    [X, Y, Z] = ndgrid(x, y, z);

    % Loop over snapshots
    for i = SnapsVec

        Dat = fullfile(DataDirectory, sprintf('T16_%03d.nc', i));
        if StreamFlag == 1
            fx  = ncread(Dat,'U');
            fy  = ncread(Dat,'V');
            fz  = ncread(Dat,'W');
            if fxFlag == 0.5
                [U0,A0,C0,rho0,T0] = BG(Parameters,BGFT,x,y,z,ncread(Dat,'time'),Dat);
                fx = fx - U0;
            else
                fx = fxFlag.*fx;
            end
            fy = fyFlag.*fy;
            fz = fxFlag.*fz;
        elseif StreamFlag == 2
            fx  = ncread(Dat,'Bx');
            fy  = ncread(Dat,'By');
            fz  = ncread(Dat,'Bz');
            if fxFlag == 0.5
                [U0,A0,C0,rho0,T0] = BG(Parameters,BGFT,x,y,z,ncread(Dat,'time'),Dat);
                fx = fx - A0;
            else
                fx = fxFlag.*fx;
            end
            fy = fyFlag.*fy;
            if fzFlag == 0.5
                [U0,A0,C0,rho0,T0] = BG(Parameters,BGFT,x,y,z,ncread(Dat,'time'),Dat);
                fz = fz - C0;
            else
                fz = fzFlag.*fz;
            end
        end

        if i == SnapsVec(1)
            Dt = 0;
        else
            Dt = ncread(Dat,'time') - t;
        end
        t = ncread(Dat,'time');

        cla;
        verts = stream3(x, y, z, permute(fx,[2,1,3]), permute(fy,[2,1,3]), permute(fz,[2,1,3]), sx, sy, sz);
        sl    = streamline(verts);
        if StreamFlag == 1
            set(sl, 'Color', 'b', 'LineWidth', 0.8);
        elseif StreamFlag == 2
            set(sl, 'Color', 'r', 'LineWidth', 0.8);
        end

        t_handle.String = [pttl,': ',sprintf('$t = $ %.4f', t)];
        drawnow;
        
        if VM ~= 3
            writeVideo(v, getframe(fig));
        else
            j = find(SnapsVec == i);
            if mod(j,FPS) == 0
                fname = fullfile(SnapFigDir,[fn0,Tag,'_Fr',num2str(Frm),'_Snap',num2str(i),'.fig']);
                savefig(fname) %Save as .fig file
                if PNG_flag == 1
                    %Save as .png file too
                    exportgraphics(gcf, fullfile(SnapFigDir,[fn0,Tag,'_Fr',num2str(Frm),'_Snap',num2str(i),'.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    %Saving raw data unavailable for streamline plotting (as of 30th April 2026).
                end
                Frm = Frm + 1; %Increment frame number
            end
        end
    end

    if VM ~= 3; close(v); end
end


%%
%--------------------------------------------------------------------------
%End of code
disp('Plotting routine complete.') 
disp(datetime) %States date and time at which the algorithm ends.

quitprotocol() %Determines whether to quit MATLAB depending on the OS.
%--------------------------------------------------------------------------
%%


function rf = CoorCheck(H_coor,V_coor)
    %Function for checking coordinates are setup correctly
    rf = 0;
    if strcmp(H_coor,V_coor)
        disp('Horizontal and vertical coordinates cannot be the same. Aborting.')
        rf = 1;
    end
    if strcmp(H_coor,'z')
        disp('z cannot be a horizontal coordinate. Aborting.')
        rf = 1;
    end
    if strcmp(V_coor,'x')
        disp('x cannot be a vertical coordinate. Aborting.')
        rf = 1;
    end
    if strcmp(H_coor,'K') == true && strcmp(V_coor,'L') == false
        disp('Cannot use any other vertical coordinate besides L when using K for horizontal coordinate. Aborting.')
        rf = 1;
    end
    if strcmp(H_coor,'K') == true && strcmp(V_coor,'L') == false
        disp('Cannot use any other horizontal coordinate besides K when using L for vertical coordinate. Aborting.')
        rf = 1;
    end
    if strcmp(H_coor,'L') == true 
        disp('Cannot use L for horizontal coordinate. Aborting.')
        rf = 1;
    end
    if strcmp(V_coor,'K') == true 
        disp('Cannot use K for vertical coordinate. Aborting.')
        rf = 1;
    end
end

function quitprotocol()
    %Protocol for whether to quit depending on the operating system being
    %run.
    if ispc || ismac
        %Commented out as it is assumed that if the code is running on a
        %PC or mac then it is likely being run in interactive mode and so MATLAB
        %should remain open once the code is finished running. Uncomment quit
        %if you wish for this not to be the case.
    
        %quit 
    
    elseif isunix
        %Assumed that it is running on a command line system and so it is
        %convenient to close the software once it is finished. Comment this out
        %if you wish for the software to remain open on a Unix system after the
        %code has finished running.
    
        quit
    end
end
