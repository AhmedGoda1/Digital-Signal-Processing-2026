% Build Lecture 08: create analysis.mlx from the plain-text source, run it,
% save its outputs, export analysis.pdf and write README.md from the results.
% Usage (from any folder): run('<path to>/Lecture08/build/build_live_script.m')
here = fileparts(mfilename('fullpath'));
root = fileparts(here);
cd(root);
src = fullfile(here, 'analysis_source.m');
dst = fullfile(root, 'analysis.mlx');
pdf = fullfile(root, 'analysis.pdf');
logFile = fullfile(here, 'build_log.txt');
fid = fopen(logFile, 'w');
ok = true;

% 1. Plain-text Live Script -> .mlx
try
    if exist(dst, 'file'); delete(dst); end
    try
        matlab.internal.liveeditor.openAndSave(src, dst);
    catch
        matlab.internal.liveeditor.openAndConvert(src, dst);
    end
    fprintf(fid, 'Created analysis.mlx\n');
catch err
    ok = false;
    fprintf(fid, 'ERROR creating mlx: %s\n', err.message);
end

% 2. Run and store outputs inside the .mlx
if ok
    try
        matlab.internal.liveeditor.executeAndSave(dst);
        fprintf(fid, 'Executed and saved analysis.mlx\n');
    catch err
        fprintf(fid, 'executeAndSave failed (%s); outputs will be produced by export Run=true\n', err.message);
    end
end

% 3. Export PDF
if ok
    try
        export(dst, pdf, 'Run', true);
        fprintf(fid, 'Exported analysis.pdf\n');
    catch err
        ok = false;
        fprintf(fid, 'ERROR exporting pdf: %s\n', err.message);
    end
end

% 4. README from the saved results
try
    R = readtable(fullfile(root, 'results', 'segmentation_results.csv'), 'TextType', 'string');
    E = readtable(fullfile(root, 'results', 'region_evidence.csv'), 'TextType', 'string');
    I = imread('rice.png');
    bg = imopen(I, strel('disk', 15));
    bgDiff = mean(double(bg(1:32,:)), 'all') - mean(double(bg(225:256,:)), 'all');
    T1 = graythresh(I);
    T2 = graythresh(imadjust(I - bg));
    rows = strings(height(R), 1);
    for k = 1:height(R)
        rows(k) = sprintf('| %s | %d | %.1f | %.1f | %.1f | %d | %d |', R.Route(k), R.Grains(k), ...
            R.MeanArea_px(k), R.StdArea_px(k), R.MedianArea_px(k), R.BottomQuarter(k), R.LargeObjects(k));
    end
    v = ver('images');
    txt = fileread(fullfile(here, 'README_template.md'));
    txt = strrep(txt, '{{MATLAB_VERSION}}', version);
    txt = strrep(txt, '{{IPT_VERSION}}', v.Version);
    txt = strrep(txt, '{{T1}}', sprintf('%.4f (gray %.1f)', T1, 255*T1));
    txt = strrep(txt, '{{T2}}', sprintf('%.4f (gray %.1f)', T2, 255*T2));
    txt = strrep(txt, '{{TABLE}}', strjoin(rows, newline));
    txt = strrep(txt, '{{BG_DIFF}}', sprintf('%.1f', bgDiff));
    txt = strrep(txt, '{{R1_BOTTOM}}', sprintf('%d', R.BottomQuarter(1)));
    txt = strrep(txt, '{{R2_BOTTOM}}', sprintf('%d', R.BottomQuarter(2)));
    txt = strrep(txt, '{{DICE3}}', sprintf('%.3f', E.DiceVsRoute2(3)));
    txt = strrep(txt, '{{R2_LARGE}}', sprintf('%d', R.LargeObjects(2)));
    f2 = fopen(fullfile(root, 'README.md'), 'w', 'n', 'UTF-8');
    fprintf(f2, '%s', txt);
    fclose(f2);
    fprintf(fid, 'Wrote README.md\n');
catch err
    ok = false;
    fprintf(fid, 'ERROR writing README: %s\n', err.message);
end

if ok
    fprintf(fid, 'BUILD OK\n');
else
    fprintf(fid, 'BUILD FAILED\n');
end
fclose(fid);
type(logFile);
