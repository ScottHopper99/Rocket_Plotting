%% AutosaveFunction
function Autosave(AS,SaveDirectory,figname)
    if AS == 1
        savefig(fullfile(SaveDirectory, [figname,'.fig']));
        exportgraphics(gcf, fullfile(SaveDirectory, [figname,'.png']), 'Resolution', 300);
        %No data save used here
    end
end