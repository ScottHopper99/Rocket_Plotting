%%% THIS FILE CONTAINS FUNCTIONS FOR PLOTTING
classdef Plt
    methods (Static)
    %-----------------
        %% Surface Plotting Function
        function SP = SPPlot(CM,f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,View_index,PNG_flag,HLims,VLims,ZLims,CLims,DS)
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
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    pltname = [pltname,'_loglogplt'];
                case 'log'
                    set(gca,'ZScale','log','ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_logplt'];
                case 'linear'
                    %Default so do nothing new                    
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
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_sp.fig']); %_sp means it is a surface plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_sp.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end
        
        
        %% Contour Plotting Function
        function CP = CPPlot(CM,f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,CLims,DS)
            isLog = contains(DS, 'log');
            if isLog
            % Ensure limits are positive
            HLims(HLims <= 0) = (1e-8)*min(abs(HLims)>0); 
            VLims(VLims <= 0) = (1e-8)*min(abs(VLims)>0);
            CLims(CLims <= 0) = (1e-8)*min(abs(CLims)>0);
            if exist('ZLims','var'), ZLims(ZLims <= 0) = (1e-8)*min(abs(ZLims)>0); end
            end
            CP = contourf(Hdat,Vdat,f,Cont_No);
            
            colormap(CM)
            switch DS
                case 'log3'
                    set(gca,'ColorScale','log','YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    pltname = [pltname,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_logplt'];
                case 'linear'
                    %Default so do nothing new                    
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
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_cp.fig']); %_cp means it is a contour plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_cp.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end
        
        
        %% Image Plotting Function
        function IP = IPPlot(CM,f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,PNG_flag,HLims,VLims,CLims,DS)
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
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    pltname = [pltname,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_logplt'];
                case 'linear'
                    %Default so do nothing new                    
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
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_ip.fig']); %_ip means it is an image plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_ip.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end

        %% Scatter Plotting Function
        function ScP = ScPPlot(CM,f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,CLims,DS)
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
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_log3plt'];
                case 'log-log'
                    set(gca,'YScale','log','XScale','log')
                    xlab = ['$\log_{10}$ ',xlab];
                    ylab = ['$\log_{10}$ ',ylab];
                    pltname = [pltname,'_loglogplt'];
                case 'log'
                    set(gca,'ColorScale','log')
                    ttle = ['$\log_{10}$ ',ttle];
                    pltname = [pltname,'_logplt'];
                case 'linear'
                    %Default so do nothing new                    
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
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_scp.fig']); %_scp means it is a scatter plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_scp.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end

        %% Time Series Plotting Function
        function TS = TSPlot(flag,name,xlab,ylab,xdat,ydat,SaveDir,PNG_flag,DS)
            if flag == 1
                TS = figure;
                plot(xdat,ydat)
                switch DS
                    case 'log-log'
                        set(gca,'YScale','log','XScale','log')
                        xlab = ['$\log_{10}$ ',xlab];
                        ylab = ['$\log_{10}$ ',ylab];
                        name = [name,'_loglogplt'];
                    
                    case 'log'
                        set(gca,'YScale','log')
                        ylab = ['$\log_{10}$ ',ylab];
                        name = [name,'_logplt'];
                    
                    case 'linear'
                        %Default so do nothing new                    
                        set(gca,'YScale','linear')
                end
                xlabel(xlab,'Interpreter','latex')
                ylabel(ylab,'Interpreter','latex')
                fname = fullfile(SaveDir,[name,'.fig']);
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDir, [name,'.png']), 'Resolution', 300);  % High-quality PNG
                end        
            else
                %Turned off. Do nothing.
            end
        end
    %-----------------
    end
end

