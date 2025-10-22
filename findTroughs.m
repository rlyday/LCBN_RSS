function findTroughs(edgeTS_file, percentDiff, outputFN)
%
% An application of edge connectivity as proposed in
% "Living on the Edge: network neuroscience beyond the nodes"
% https://doi.org/10.1016/j.tics.2023.08.009
%
% % Procedure:
%   1. Zscore Nodal Time series data
%   2. For every edge (pair of nodes) create edge ts. dot product of nodal TS
%   3. Take each time point , square values in eges TS, sum them, sqrt the sum
%
% % Inputs:
%           edgeTS_file - csv output file from edgeTS
%           percentDiff - value < 1 that is the percentage difference
%                         that must be attained to qualify as a trough.
%           outputFN - csv file to save the trough information
%
% % Release:
%   Oct 20, 2025
%
% %  Warning: This code is provided "as is"
%             Use at your own risk


data = load(edgeTS_file);

fid = fopen(outputFN, 'w');
fprintf(fid, 'Trough Duration, Peak Height, Peak Height 1, Peak Height 2, Peak Height Average, Peak Number\n');


count = 1;
troVals = [];
troLocs = [];
peakVals = [];
peakLocs =[];
for y = 2:length(data)
    preVal = data(y-1);
    currVal = data(y);
    if y < length(data)
        nextVal = data(y+1);
        if (((currVal-preVal)/preVal) < 0) && (((currVal-nextVal)/nextVal) < 0)
            troLocs(count) = y;
            troVals(count) = currVal;
            count = count + 1;
        end
    else
        if ((currVal-preVal)/preVal) < 0
            troLocs(count) = y;
            troVals(count) = currVal;
            count = count + 1;
        end
    end
end

for y = 1:length(troVals)-1
    temp = zeros(size(data));
    temp(troLocs(y):troLocs(y+1)) = 1;
    temp = temp .* data;
    [peakVals(y), peakLocs(y)] = max(temp);
end

% combine locs
locs = sort([troLocs peakLocs],'ascend');
removeFlag = false(size(locs));


% check for percDiff
percDiffVals = abs((data(locs(1:end-1))-data(locs(2:end)))./data(locs(1:end-1)));

percDiffVals_bin = percDiffVals < percentDiff;

count = 0;
for y = 1:length(percDiffVals)
    % even = peak
    if percDiffVals_bin(y)
        count = count + 1;
    elseif count == 1
        removeFlag([y, y-1]) = 1;
        count = 0;
    elseif ~mod(count,2) && count > 0% if this is even, we have an issue
        tempLocs = y-count:y;
        if mod(y-1,2)
            [~,saveLoc] = max(data(locs(tempLocs)));
            removeFlag(tempLocs) = 1;
            removeFlag(tempLocs(saveLoc)) = 0;
        else
            [~,saveLoc] = min(data(locs(tempLocs)));
            removeFlag(tempLocs) = 1;
            removeFlag(tempLocs(saveLoc)) = 0;
        end
        count = 0;
    elseif count > 0
        tempLocs = y-count:y;
        removeFlag(tempLocs) = 1;
        count = 0;
    end
end

locs_clean = locs;
locs_clean(removeFlag) = [];
troLocs = locs_clean(1:2:end);
troVals = data(troLocs);
peakLocs =locs_clean(2:2:end);
peakVals = data(peakLocs);



trough_duration(x)=mean(troLocs(2:end)-troLocs(1:end-1));
peak_height(x)=mean(peakVals);
peak_height1(x)=peak_height(x)-mean(troVals(1:end-1));
peak_height2(x)=peak_height(x)-mean(troVals(2:end));
peak_height_average(x)=mean([peak_height1(x),peak_height2(x)]);
peak_number(x)=length(peakVals);
fprintf(fid, '%d,%.10f,%.10f,%.10f,%.10f,%.10f,%d\n',subIDs(x),trough_duration(x), peak_height(x), peak_height1(x), peak_height2(x), peak_height_average(x), peak_number(x));



outFN = [outDir '/' num2str(subIDs(x)) '_trough_peak.csv'];
fid = fopen(outFN, 'w');
fprintf(fid, 'Tr1_loc,Tr1_val,Peak_loc,Peak_val,Tr2_loc,Tr2_val\n');
for y = 1:length(troVals)-1
    fprintf(fid, '%d,%.10f,%d,%.10f,%d,%.10f\n', troLocs(y), troVals(y), peakLocs(y), peakVals(y), troLocs(y+1), troVals(y+1));
end
fclose(fid);
