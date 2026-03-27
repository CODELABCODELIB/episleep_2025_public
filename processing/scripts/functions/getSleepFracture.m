function data = getSleepFracture(data)
% GETSLEEPFRACTURE Computes sleep fracture fraction for each night.
%
%   data = getSleepFracture(data)
%
%   For each participant and each night, calculates the longest uninterrupted
%   sleep segment as a fraction of total sleep duration. Interruptions are
%   identified by tap timestamps occurring between sleep onset and wake time.
%   A value of 1 indicates no interruptions; lower values indicate more
%   fragmented sleep.
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .tapsDuringSleep - cell array of tap timestamp vectors (POSIX ms)
%                 .sleepTime       - vector of sleep onset times (POSIX ms)
%                 .wakeTime        - vector of wake times (POSIX ms)
%                 .sleepDuration   - vector of sleep durations (hours)
%
%   Output:
%       data - same struct with added field:
%                 .sleepFractureFraction - vector of longest-segment fractions
%                   (01) per night, NaN where data is unavailable.

for i = 1:length(data)
    if ~isempty(fieldnames(data(i).sleepInfo))
        tapsDuringSleep = data(i).sleepInfo.tapsDuringSleep;
        sleepTime = data(i).sleepInfo.sleepTime;
        wakeTime = data(i).sleepInfo.wakeTime;
        sleepDuration = data(i).sleepInfo.sleepDuration;

        sff = nan(length(tapsDuringSleep),1);
        for j = 1:length(tapsDuringSleep)
            combinedTimestamps = [sleepTime(j); tapsDuringSleep{j}; wakeTime(j)];
            fractions = diff(combinedTimestamps)/1000/60/60;
            sff(j) = max(fractions)/sleepDuration(j);
        end

%         figure(1)
%         histogram(sff,'BinWidth',0.05)
%         xlim([0.4,1])

        data(i).sleepFractureFraction = sff';

    else
        data(i).sleepFractureFraction = [];
    end
end

