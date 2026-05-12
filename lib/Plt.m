%%% THIS FILE CONTAINS FUNCTIONS FOR PLOTTING
classdef Plt
    methods (Static)
    %-----------------
        %% Surface Plotting Function
        function SP = SPPlot(CM,f,Hdat,Vdat,xlab0,ylab0,ttle0,pltname0,SaveDir,Plt_mode,View_index,PNG_flag,HLims,VLims,ZLims,CLims,DS)
            isLog = contains(DS, 'log');
            if isLog
            % Ensure limits are positive
            HLims(HLims <= 0) = (1e-8)*min(abs(HLims)>0); 
            VLims(VLims <= 0) = (1e-8)*min(abs(VLims)>0);
            CLims(CLims <= 0) = (1e-8)*min(abs(CLims)>0);
            if exist('ZLims','var'), ZLims(ZLims <= 0) = (1e-8)*min(abs(ZLims)>0); end
            end
            figure;
            SP = surf(Hdat,Vdat,f,'EdgeColor','none');
            view(View_index);
            colormap(CM)
            switch DS
                case 'log3'
                    set(gca,'ZScale','log','YScale','log','XScale','log','ColorScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    ttle = ['$\log_{10}$ ',ttle0];
                    pltname = [pltname0,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    pltname = [pltname0,'_loglogplt'];
                case 'log'
                    set(gca,'ZScale','log','ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle0];
                    xlab = xlab0; ylab = ylab0;
                    pltname = [pltname0,'_logplt'];
                case 'linear'
                    %Default so do nothing new     
                    pltname = pltname0;
                    xlab = xlab0; ylab = ylab0;
                    ttle = ttle0;
            end
            if abs(ZLims(end) - ZLims(1)) > 0
                zlim(ZLims)
            else
                %Constant so no need for vertical or colour limits
            end
            
            if abs(CLims(end) - CLims(1)) > 0
                colorbar
                clim(CLims)
            else
                %Constant so no need for vertical or colour limits
            end
            xlim(HLims)
            ylim(VLims)
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            %Flip z if present
            if strcmp(ylab0,'$ z $') || strcmp(ylab0,'$z$')
                set(gca,'YDir','reverse')
            end
            if Plt_mode == 1
                fname = fullfile(SaveDir, [pltname,'_sp.fig']); %_sp means it is a surface plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [pltname,'_sp.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.Hdat = Hdat;
                    PD.Vdat = Vdat;
                    PD.f = f;
                    PD.xlab0 = xlab0;
                    PD.ylab0 = ylab0;
                    PD.CLims = CLims;
                    PD.ZLims = ZLims;
                    PD.HLims = HLims;
                    PD.VLims = VLims;
                    PD.ttle0 = ttle0;
                    PD.DS = DS;
                    PD.CM = CM;
                    PD.pltname0 = pltname0;
                    PD.Plt_mode = Plt_mode;
                    PD.View_index = View_index;
                    PD.ReplotFunc = 'SPPlot';
                    save(fullfile(SaveDir, [pltname,'_sp.mat']), '-struct', 'PD', '-v7.3');
                end
            end
        end
        
        
        %% Contour Plotting Function
        function CP = CPPlot(CM,f,Hdat,Vdat,xlab0,ylab0,ttle0,pltname0,SaveDir,Plt_mode,Cont_No,PNG_flag,HLims,VLims,CLims,DS)
            isLog = contains(DS, 'log');
            if isLog
                % Ensure limits are positive
                HLims(HLims <= 0) = (1e-8)*min(abs(HLims)>0); 
                VLims(VLims <= 0) = (1e-8)*min(abs(VLims)>0);
                CLims(CLims <= 0) = (1e-8)*min(abs(CLims)>0);
                if exist('ZLims','var'), ZLims(ZLims <= 0) = (1e-8)*min(abs(ZLims)>0); end
                
                % Generate logarithmically spaced contour levels instead of an integer
                % Handles cases where CLims is predefined, otherwise falls back to data min/max
                if abs(CLims(end) - CLims(1)) > 0
                    levels = logspace(log10(CLims(1)), log10(CLims(end)), Cont_No);
                else
                    levels = logspace(log10(min(f(:))), log10(max(f(:))), Cont_No);
                end
                CP = contourf(Hdat, Vdat, f, levels);
            else
                % Default linear contour spacing
                CP = contourf(Hdat,Vdat,f,Cont_No);
            end
            
            colormap(CM)
            switch DS
                case 'log3'
                    set(gca,'ColorScale','log','YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    ttle = ['$\log_{10}$ ',ttle0];
                    pltname = [pltname0,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    pltname = [pltname0,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle0];
                    xlab = xlab0; ylab = ylab0;
                    pltname = [pltname0,'_logplt'];
                case 'linear'
                    %Default so do nothing new      
                    pltname = pltname0;
                    xlab = xlab0; ylab = ylab0;
                    ttle = ttle0;
            end
            if abs(CLims(end) - CLims(1)) > 0
                colorbar
                clim(CLims)
            else
                %Constant so no need for vertical or colour limits
            end
            xlim(HLims)
            ylim(VLims)
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            %Flip z if present
            if strcmp(ylab0,'$ z $') || strcmp(ylab0,'$z$')
                set(gca,'YDir','reverse')
            end
            if Plt_mode == 1
                fname = fullfile(SaveDir, [pltname,'_cp.fig']); %_cp means it is a contour plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [pltname,'_cp.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.Hdat = Hdat;
                    PD.Vdat = Vdat;
                    PD.f = f;
                    PD.xlab0 = xlab0;
                    PD.ylab0 = ylab0;
                    PD.CLims = CLims;
                    PD.HLims = HLims;
                    PD.VLims = VLims;
                    PD.ttle0 = ttle0;
                    PD.DS = DS;
                    PD.CM = CM;
                    PD.Cont_No = Cont_No;
                    PD.pltname0 = pltname0;
                    PD.Plt_mode = Plt_mode;
                    PD.ReplotFunc = 'CPPlot';
                    save(fullfile(SaveDir, [pltname,'_cp.mat']), '-struct', 'PD', '-v7.3');
                end
            end
        end
        
        
        %% Image Plotting Function
        function IP = IPPlot(CM,f,Hdat,Vdat,xlab0,ylab0,ttle0,pltname0,SaveDir,Plt_mode,PNG_flag,HLims,VLims,CLims,DS)
            isLog = contains(DS, 'log');
            if isLog
            % Ensure limits are positive
            HLims(HLims <= 0) = (1e-8)*min(abs(HLims)>0); 
            VLims(VLims <= 0) = (1e-8)*min(abs(VLims)>0);
            CLims(CLims <= 0) = (1e-8)*min(abs(CLims)>0);
            if exist('ZLims','var'), ZLims(ZLims <= 0) = (1e-8)*min(abs(ZLims)>0); end
            end
            IP = imagesc(Hdat,Vdat,f);

            colormap(CM)
            switch DS
                case 'log3'
                    set(gca,'ColorScale','log','YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    ttle = ['$\log_{10}$ ',ttle0];
                    pltname = [pltname0,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    pltname = [pltname0,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle0];
                    xlab = xlab0; ylab = ylab0;
                    pltname = [pltname0,'_logplt'];
                case 'linear'
                    %Default so do nothing new  
                    pltname = pltname0;
                    xlab = xlab0; ylab = ylab0;
                    ttle = ttle0;
            end
            if abs(CLims(end) - CLims(1)) > 0
                colorbar
                clim(CLims)
            else
                %Constant so no need for vertical or colour limits
            end
            xlim(HLims)
            ylim(VLims)
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            %Flip z if present
            if strcmp(ylab0,'$ z $') || strcmp(ylab0,'$z$')
                set(gca,'YDir','reverse')
            end
            if Plt_mode == 1
                fname = fullfile(SaveDir, [pltname,'_ip.fig']); %_ip means it is an image plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [pltname,'_ip.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.Hdat = Hdat;
                    PD.Vdat = Vdat;
                    PD.f = f;
                    PD.xlab0 = xlab0;
                    PD.ylab0 = ylab0;
                    PD.CLims = CLims;
                    PD.HLims = HLims;
                    PD.VLims = VLims;
                    PD.ttle0 = ttle0;
                    PD.DS = DS;
                    PD.CM = CM;
                    PD.pltname0 = pltname0;
                    PD.Plt_mode = Plt_mode;
                    PD.ReplotFunc = 'IPPlot';
                    save(fullfile(SaveDir, [pltname,'_ip.mat']), '-struct', 'PD', '-v7.3');
                end

            end
        end

        %% Scatter Plotting Function
        function ScP = ScPPlot(CM,f,Hdat,Vdat,xlab0,ylab0,ttle0,pltname0,SaveDir,Plt_mode,Cont_No,PNG_flag,HLims,VLims,CLims,DS)
            isLog = contains(DS, 'log');
            if isLog
            % Ensure limits are positive
            HLims(HLims <= 0) = (1e-8)*min(abs(HLims)>0); 
            VLims(VLims <= 0) = (1e-8)*min(abs(VLims)>0);
            CLims(CLims <= 0) = (1e-8)*min(abs(CLims)>0);
            if exist('ZLims','var'), ZLims(ZLims <= 0) = (1e-8)*min(abs(ZLims)>0); end
            end
            [H,V] = ndgrid(Hdat,Vdat);
            %Assume 1e-10 to be lower bound value below which we
            %will mask out data points.
            idx = abs(f(:))>min(CLims);
            sz = Cont_No; %Use the value assigned in Cont_No as the size of the points rather than the number of contours here
            ScP = scatter(H(idx),V(idx),sz,f(idx),'filled');

            colormap(CM)
            switch DS
                case 'log3'
                    set(gca,'ColorScale','log','YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    ttle = ['$\log_{10}$ ',ttle0];
                    pltname = [pltname0,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab0];
                    ylab = ['$\log_{10}$ ',ylab0];
                    pltname = [pltname0,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle0];
                    xlab = xlab0; ylab = ylab0;
                    pltname = [pltname0,'_logplt'];
                case 'linear'
                    %Default so do nothing new   
                    pltname = pltname0;
                    xlab = xlab0; ylab = ylab0;
                    ttle = ttle0;
            end
            if abs(CLims(end) - CLims(1)) > 0
                colorbar
                clim(CLims)
            else
                %Constant so no need for vertical or colour limits
            end
            xlim(HLims)
            ylim(VLims)
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            %Flip z if present
            if strcmp(ylab0,'$ z $') || strcmp(ylab0,'$z$')
                set(gca,'YDir','reverse')
            end
            if Plt_mode == 1
                fname = fullfile(SaveDir, [pltname,'_scp.fig']); %_scp means it is a scatter plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [pltname,'_scp.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.Hdat = Hdat;
                    PD.Vdat = Vdat;
                    PD.f = f;
                    PD.xlab0 = xlab0;
                    PD.ylab0 = ylab0;
                    PD.CLims = CLims;
                    PD.HLims = HLims;
                    PD.VLims = VLims;
                    PD.ttle0 = ttle0;
                    PD.DS = DS;
                    PD.CM = CM;
                    PD.Cont_No = Cont_No;
                    PD.pltname0 = pltname0;
                    PD.Plt_mode = Plt_mode;
                    PD.ReplotFunc = 'ScPPlot';
                    save(fullfile(SaveDir, [pltname,'_scp.mat']), '-struct', 'PD', '-v7.3');
                end
            end
        end


        %% Isosurface Plotting Function
        function ISP = ISPPlot(cutoff,CM,f,x,y,z,xlab,ylab,zlab,ttle,pltname,SaveDir,Plt_mode,Cont_No,PNG_flag,CLims,View_index)
            %No data scale or axis limits allowed for isosurface plots
            lb = min(CLims(:));
            ub = max(CLims(:));

            cv = linspace(lb,ub,Cont_No);
            cv(abs(cv)<cutoff) = [];
           
            figure
            hold on;
            for i = 1:length(cv)
                isosurface(y,x,z,f, cv(i));
            end
            
            colorbar
            clim(CLims)

            view(View_index);
            xlim([min(y(:)),max(y(:))]); ylim([min(x(:)),max(x(:))]); zlim([min(z(:)),max(z(:))]); 
            
            camlight;
            lighting gouraud;
            

            colormap(CM);
            xlabel(ylab,'Interpreter','latex')
            ylabel(xlab,'Interpreter','latex')
            zlabel(zlab,'Interpreter','latex')
            set(gca,'ZDir','reverse')
            title(ttle,'Interpreter','latex')
            if cutoff ~= 0
                subtitle(['\textit{(Magnitudes  < ',num2str(cutoff),' omitted)}'],'Interpreter','latex')
                %Doesn't mention omitting anything if cutoff is 0
            end
            hold off;
            ISP = gca;
            if Plt_mode == 1
                fname = fullfile(SaveDir, [pltname,'_isp.fig']); %_cp means it is a contour plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [pltname,'_isp.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.x = x;
                    PD.y = y;
                    PD.z = z;
                    PD.f = f;
                    PD.xlab = xlab;
                    PD.ylab = ylab;
                    PD.zlab = zlab;
                    PD.CLims = CLims;
                    PD.ttle = ttle;
                    PD.CM = CM;
                    PD.cutoff = cutoff;
                    PD.Cont_No = Cont_No;
                    PD.pltname = pltname;
                    PD.Plt_mode = Plt_mode;
                    PD.ReplotFunc = 'ISPPlot';
                    save(fullfile(SaveDir, [pltname,'_isp.mat']), '-struct', 'PD', '-v7.3');
                end
            end
        end
        %% Time Series Plotting Function
        function TS = TSPlot(flag,name0,xlab0,ylab0,xdat,ydat,SaveDir,PNG_flag,DS)
            if flag == 1
                TS = figure;
                plot(xdat,ydat)
                switch DS
                    case 'log-log'
                        set(gca,'YScale','log','XScale','log')
                        xlab = ['$\log_{10}$ ',xlab0];
                        ylab = ['$\log_{10}$ ',ylab0];
                        name = [name0,'_loglogplt'];
                    
                    case 'log'
                        set(gca,'YScale','log')
                        xlab = xlab0;
                        ylab = ['$\log_{10}$ ',ylab0];
                        name = [name0,'_logplt'];
                    
                    case 'linear'
                        %Default so do nothing new                    
                        set(gca,'YScale','linear')
                        name = name0;
                        xlab = xlab0; ylab = ylab0;
                end
                xlabel(xlab,'Interpreter','latex')
                ylabel(ylab,'Interpreter','latex')
                fname = fullfile(SaveDir,[name,'.fig']);
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [name,'.png']), 'Resolution', 300);  % High-quality PNG
                elseif PNG_flag == 2
                    PD.xdat = xdat;
                    PD.ydat = ydat;
                    PD.xlab0 = xlab0;
                    PD.ylab0 = ylab0;
                    PD.name0 = name0;
                    PD.DS = DS;
                    PD.flag = flag;
                    PD.ReplotFunc = 'TSPlot';
                    save(fullfile(SaveDir, [name,'.mat']), '-struct', 'PD', '-v7.3');
                end        
            else
                %Turned off. Do nothing.
            end
        end
    %-----------------
    end
end

