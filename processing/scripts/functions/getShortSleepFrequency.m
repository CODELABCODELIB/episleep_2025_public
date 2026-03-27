function data = getShortSleepFrequency(data)
% GETSHORTSLEEPFREQUENCY Counts short sleep nights (<6h) over sliding
% 7-day windows with 7-day step size.
%
%   data = getShortSleepFrequency(data)
%
%   For each participant, counts the number of nights with sleep duration
%   below 6 hours within non-overlapping 7-day windows. Windows containing
%   any NaN sleep durations yield NaN. Also computes sliding-window
%   averages for daylight hours, age, and DST transition flags.
%
%   Input:
%       data - struct array with fields:
%                 .sleepInfo.sleepDuration              - vector of sleep durations (hours)
%                 .daylightHours                        - vector of daylight hours per day
%                 .Age                                  - vector of age values per day
%                 .daylightSavingOnsetWithin1Week       - logical vector (DST onset)
%                 .daylightSavingReversalWithin1Week    - logical vector (DST reversal)
%
%   Output:
%       data - same struct with added field shortSleepFrequency containing:
%                 .frequencies        - count of <6h nights per window
%                 .daylighthours      - mean daylight hours per window
%                 .age                - mean age per window
%                 .daylightsavingstart - logical, DST onset within window
%                 .daylightsavingstop  - logical, DST reversal within window

for i = 1:length(data)
    if ~isempty(fieldnames(data(i).sleepInfo))
        sleepDuration = data(i).sleepInfo.sleepDuration;
    
        windowSize = 7;
        lag = 7;
    
        frequencies = [];
    
        for j = 1:lag:(length(sleepDuration) - windowSize + 1)  
            segmentSleepDuration = sleepDuration(j:j+windowSize-1);

            if ~anynan(segmentSleepDuration)
                segmentShortSleepFrequency = sum(segmentSleepDuration < 6);
            else
                segmentShortSleepFrequency = nan;
            end    
            frequencies = [frequencies, segmentShortSleepFrequency];
        end

        data(i).shortSleepFrequency.frequencies = frequencies;
        data(i).shortSleepFrequency.daylighthours = getSlidingWindowAverage(data(i).daylightHours, windowSize, lag);
        data(i).shortSleepFrequency.age = getSlidingWindowAverage(data(i).Age, windowSize, lag);
        data(i).shortSleepFrequency.daylightsavingstart = getSlidingWindowAverage(data(i).daylightSavingOnsetWithin1Week, windowSize, lag) > 0;
        data(i).shortSleepFrequency.daylightsavingstop = getSlidingWindowAverage(data(i).daylightSavingReversalWithin1Week, windowSize, lag) > 0;
    else
        data(i).shortSleepFrequency = struct();
    end
end

