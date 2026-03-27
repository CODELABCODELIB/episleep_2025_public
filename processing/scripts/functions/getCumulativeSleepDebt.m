function data = getCumulativeSleepDebt(data)
% GETCUMULATIVESLEEPDEBT Calculates cumulative sleep debt and contextual
% variables over sliding 14-day windows with 7-day step size.
%
%   data = getCumulativeSleepDebt(data)
%
%   For each participant, computes cumulative sleep debt relative to an
%   8-hour reference across non-overlapping 14-day windows (step size 7).
%   Windows containing any NaN sleep durations yield NaN. Also computes
%   sliding-window averages for daylight hours, age, and flags indicating
%   whether a DST transition falls within each window.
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
%       data - same struct with added field cumulativeSleepDebt containing:
%                 .debt               - total sleep debt per window (hours)
%                 .debtsPerDay        - cumulative debt within each window (matrix)
%                 .daylighthours      - mean daylight hours per window
%                 .age                - mean age per window
%                 .daylightsavingstart - logical, DST onset within window
%                 .daylightsavingstop  - logical, DST reversal within window

for i = 1:length(data)
    if ~isempty(fieldnames(data(i).sleepInfo))
        sleepDuration = data(i).sleepInfo.sleepDuration;
    
        windowSize = 14;
        lag = 7;
    
        debts = [];
        debtsPerDay = [];
    
        for j = 1:lag:(length(sleepDuration) - windowSize + 1)  
            segmentSleepDuration = sleepDuration(j:j+windowSize-1);
            if ~anynan(segmentSleepDuration)
                segmentDebt = sum(8 - segmentSleepDuration);
                segmentDebtPerDay = cumsum(8 - segmentSleepDuration);
            else
                segmentDebt = nan;
                segmentDebtPerDay = nan(1, length(segmentSleepDuration));
            end
            debts = [debts, segmentDebt];
            debtsPerDay = [debtsPerDay; segmentDebtPerDay];
        end

        data(i).cumulativeSleepDebt.debt = debts;
        data(i).cumulativeSleepDebt.debtsPerDay = debtsPerDay;
        data(i).cumulativeSleepDebt.daylighthours = getSlidingWindowAverage(data(i).daylightHours, windowSize, lag);
        data(i).cumulativeSleepDebt.age = getSlidingWindowAverage(data(i).Age, windowSize, lag);
        data(i).cumulativeSleepDebt.daylightsavingstart = getSlidingWindowAverage(data(i).daylightSavingOnsetWithin1Week, windowSize, lag) > 0;
        data(i).cumulativeSleepDebt.daylightsavingstop = getSlidingWindowAverage(data(i).daylightSavingReversalWithin1Week, windowSize, lag) > 0;
    else
        data(i).cumulativeSleepDebt = struct();
    end
end

