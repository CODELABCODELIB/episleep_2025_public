function data = checkTapCount(data)
% CHECKTAPCOUNT Filters sleep data by removing weeks with insufficient tap counts.
%
%   data = checkTapCount(data)
%
%   For each participant, groups nights into non-overlapping 7-day windows
%   aligned to weeks (SundaySaturday). If the median tap count for a window
%   is below 1000, all nights in that window are set to NaN. Nights before
%   the first full week and after the last full week are also marked as
%   insufficient. The original unfiltered sleep durations are preserved in
%   sleepInfo.sleepDurationUnfiltered.
%
%   Input:
%       data - struct array with field sleepInfo containing:
%                 .dayBeforeSleep          - vector of POSIX timestamps (ms)
%                 .tapCountsDayBeforeSleep - vector of daily tap counts
%                 .sleepDuration           - vector of sleep durations
%
%   Output:
%       data - same struct with sleepDuration NaN'd for insufficient weeks
%              and sleepDurationUnfiltered added.

insufficientCounter = 0;

% print descriptives
disp('STATS BEFORE LOW TAP COUNT REMOVAL')

oldTotalNonNan = printDescriptives(data);

for i = 1:length(data)
    data(i).sleepInfo.sleepDurationUnfiltered = data(i).sleepInfo.sleepDuration;

    dayBeforeSleep = data(i).sleepInfo.dayBeforeSleep;
    tapCounts = data(i).sleepInfo.tapCountsDayBeforeSleep;
    
    dt = datetime(dayBeforeSleep/1000, 'ConvertFrom', 'posixtime');
    dayOfWeek = weekday(dt);  % 1 = Sunday 
    firstSunday = find(dayOfWeek == 1, 1);  % Sunday is day before Monday >> the night after Sunday is the night before Monday.

    windowSize = 7;
    lag = 7;

    sufficientTaps = zeros(1,firstSunday-1);  % days before first Sunday night are marked as insufficient

    for j = firstSunday:lag:(length(dayBeforeSleep) - windowSize + 1)  
        % First night of a window is the night before Monday, the night
        % that starts on Sunday
        
        segmentTapCounts = tapCounts(j:j+windowSize-1);

        if median(segmentTapCounts) >= 1000
            sufficient = ones(1, windowSize);
        else 
            sufficient = zeros(1, windowSize);
            insufficientCounter = insufficientCounter + sum(ones(1, windowSize));
        end    
        sufficientTaps = [sufficientTaps, sufficient];
    end

    sufficientTaps(end+1:length(tapCounts)) = 0;  % remaining days are marked as insufficient

    data(i).sleepInfo.sleepDuration(~sufficientTaps) = nan;  % remove nights that belong to insufficient taps week
    
end

disp('STATS AFTER LOW TAP COUNT REMOVAL')
newTotalNonNan = printDescriptives(data);

disp(['Removed ', num2str(oldTotalNonNan - newTotalNonNan), ' nights due to too few taps'])

end
