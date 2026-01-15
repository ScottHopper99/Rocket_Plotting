%%% THIS FILE CONTAINS FUNCTIONS FOR PLOTTING
classdef Plt
    methods (Static)
    %-----------------
        %% Surface Plotting Function
        function SP = SPPlot(f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,View_index,PNG_flag,HLims,VLims,ZLims,CLims)
            figure;
            SP = surf(Hdat,Vdat,f,'EdgeColor','none');
            view(View_index);
            zlim(ZLims)
            clim(CLims)
            xlim(HLims)
            ylim(VLims)
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            colorbar
            colormap("jet")
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_sp.fig']); %_sp means it is a surface plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_sp.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end
        
        
        %% Contour Plotting Function
        function CP = CPPlot(f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,Cont_No,PNG_flag,HLims,VLims,CLims)
            CP = contourf(Hdat,Vdat,f,Cont_No);
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            clim(CLims)
            xlim(HLims)
            ylim(VLims)
            colorbar
            colormap("jet")
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_cp.fig']); %_cp means it is a contour plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_cp.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end
        
        
        %% Image Plotting Function
        function IP = IPPlot(f,Hdat,Vdat,xlab,ylab,ttle,pltname,SaveDirectory,Plt_mode,PNG_flag,HLims,VLims,CLims)
            IP = imagesc(Hdat,Vdat,f);
            xlabel(xlab,'Interpreter','latex')
            ylabel(ylab,'Interpreter','latex')
            title(ttle,'Interpreter','latex')
            clim(CLims)
            xlim(HLims)
            ylim(VLims)
            colorbar
            colormap("jet")
            if Plt_mode == 1
                fname = fullfile(SaveDirectory, [pltname,'_ip.fig']); %_ip means it is an image plot
                savefig(fname)
                if PNG_flag == 1
	                exportgraphics(gcf, fullfile(SaveDirectory, [pltname,'_ip.png']), 'Resolution', 300);  % High-quality PNG
                end
            end
        end



        %% Time Series Plotting Function
        function TS = TSPlot(flag,name,xlab,ylab,xdat,ydat,SaveDir,PNG_flag)
            if flag == 1
                TS = figure;
                plot(xdat,ydat)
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

