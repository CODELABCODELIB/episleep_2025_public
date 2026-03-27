function data = getSocialJetlag(data)
% GETSOCIALJETLAG Calculates social jetlag over week-aligned 7-day windows.
%
%   data = getSocialJetlag(data)
%
%   For each participant, computes social jetlag as the absolute difference
%   in mean midsleep time between weekday nights (SunThu, i.e. the 5
%   nights before workdays) and weekend nights (FriSat). Windows are
%   aligned to start on Sunday and advance in 7-day steps. Windows
%   containing any NaN values yield NaN. Also computes sliding-window
%   averages for daylight hours, age, and DST transition flags starting
%   from the first Sunday.
%
%   Input:
%       data - struct array with fields:
%                 .sleepInfo.dayBeforeSleep              - vector of POSIX timestamps (ms)
%                 .sleepInfo.sleepDuration               - vector of sleep durations (hours)
%                 .midSleepTime                          - vector of midsleep times (POSIX ms)
%                 .daylightHours                         - vector of daylight hours per day
%                 .Age                                   - vector of age values per day
%                 .daylightSavingOnsetWithin1Week        - logical vector (DST onset)
%                 .daylightSavingReversalWithin1Week     - logical vector (DST reversal)
%
%   Output:
%       data - same struct with added field socialJetlag containing:
%                 .jetlags            - social jetlag per window (hours)
%                 .daylighthours      - mean daylight hours per window
%                 .age                - mean age per window
%                 .daylightsavingstart - logical, DST onset within window
%                 .daylightsavingstop  - logical, DST reversal within window

for i = 1:length(data)
    if ~isempty(fieldnames(data(i).sleepInfo))
        midSleepTime = data(i).midSleepTime;
        dayBeforeSleep = data(i).sleepInfo.dayBeforeSleep;
        distanceToMidSleep = (midSleepTime - dayBeforeSleep)/1000/60/60;  % hours

        dt = datetime(dayBeforeSleep/1000, 'ConvertFrom', 'posixtime');
        dayOfWeek = weekday(dt);  % 1 = Sunday 
        firstSunday = find(dayOfWeek == 1, 1);  % Sunday is day before Monday >> the night after Sunday is the night before Monday.

        windowSize = 7;
        lag = 7;
    
        jetlags = [];
    
        for j = firstSunday:lag:(length(distanceToMidSleep) - windowSize + 1)  
            % First night of a window is the night before Monday, a workday night (the night that starts on Sunday).
            % First 5 nights are the weekday nights.
            % Last 2 nights are the weekend nights.
            
            segmentDistanceToMidSleep = distanceToMidSleep(j:j+windowSize-1);

            if ~anynan(segmentDistanceToMidSleep)
                jetlag = abs(mean(segmentDistanceToMidSleep(1:5))-mean(segmentDistanceToMidSleep(6:7)));
            else
                jetlag = nan;
            end    
            jetlags = [jetlags, jetlag];
        end

        data(i).socialJetlag.jetlags = jetlags;
        data(i).socialJetlag.daylighthours = getSlidingWindowAverage(data(i).daylightHours(firstSunday:end), windowSize, lag);
        data(i).socialJetlag.age = getSlidingWindowAverage(data(i).Age(firstSunday:end), windowSize, lag);
        data(i).socialJetlag.daylightsavingstart = getSlidingWindowAverage(data(i).daylightSavingOnsetWithin1Week(firstSunday:end), windowSize, lag) > 0;
        data(i).socialJetlag.daylightsavingstop = getSlidingWindowAverage(data(i).daylightSavingReversalWithin1Week(firstSunday:end), windowSize, lag) > 0;
    else
        data(i).socialJetlag = struct();
    end
end

