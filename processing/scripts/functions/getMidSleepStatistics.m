function data = getMidSleepStatistics(data)
% GETMIDSLEEPSTATISTICS Computes circular statistics of midsleep timing
% over sliding 30-day windows with 7-day step size.
%
%   data = getMidSleepStatistics(data)
%
%   For each participant, converts midsleep times to circular angles
%   (hour-of-day mapped to 02p) in the 'Europe/Amsterdam' timezone, then
%   computes the circular mean angle and mean resultant vector length per
%   window. The mean vector length quantifies regularity of sleep timing
%   (1 = perfectly consistent, 0 = uniformly spread). Windows with fewer
%   than half valid (non-NaN) observations yield NaN. Also computes
%   sliding-window averages for daylight hours, age, and DST flags.
%
%   Input:
%       data - struct array with fields:
%                 .midSleepTime                          - vector of midsleep times (POSIX ms)
%                 .sleepInfo (with non-empty fieldnames)
%                 .daylightHours                         - vector of daylight hours per day
%                 .Age                                   - vector of age values per day
%                 .daylightSavingOnsetWithin1Week        - logical vector (DST onset)
%                 .daylightSavingReversalWithin1Week     - logical vector (DST reversal)
%
%   Output:
%       data - same struct with added field midSleepStatistics containing:
%                 .anglemeans         - circular mean midsleep angle per window (rad)
%                 .anglemeansX        - cosine of circular mean per window
%                 .anglemeansY        - sine of circular mean per window
%                 .meanvectorlengths  - mean resultant length per window (01)
%                 .daylighthours      - mean daylight hours per window
%                 .age                - mean age per window
%                 .daylightsavingstart - logical, DST onset within window
%                 .daylightsavingstop  - logical, DST reversal within window

for i = 1:length(data)
    if ~isempty(fieldnames(data(i).sleepInfo))
        midSleepTime = data(i).midSleepTime;
        
        dt = datetime(midSleepTime/1000, 'ConvertFrom', 'posixtime', 'TimeZone', 'Europe/Amsterdam'); % Convert to datetime
        hourOfDay = hour(dt) + minute(dt)/60;

        windowSize = 30;
        lag = 7;
    
        anglemeans = [];
        meanvectorlengths = [];

        angles = (hourOfDay/24)*2*pi;  % radians

%         % Validate by plotting
%         angles24clock = angles-0.5*pi;
%         anglesX = cos(angles24clock);
%         anglesY = -sin(angles24clock);

%         anglesX = cos(angles);
%         anglesY = sin(angles);
%         figure, polarplot(angles, ones(1,length(angles)), '*')
%         ax = gca;
%         ax.ThetaDir = 'clockwise';
%         ax.ThetaZeroLocation = 'top';

    
        for j = 1:lag:(length(angles) - windowSize + 1)  
            
            segmentAngles = angles(j:j+windowSize-1);

            if sum(isnan(segmentAngles)) < windowSize/2

                segmentAngles = segmentAngles(~isnan(segmentAngles));
                angleX = cos(segmentAngles);
                angleY = sin(segmentAngles);
    
                angleXmean = mean(angleX);
                angleYmean = mean(angleY);
    
                anglemean = mod(atan2(angleYmean, angleXmean), 2*pi);

                meanvectorlength = 1/length(segmentAngles) * sqrt(sum(angleX).^2 + sum(angleY).^2);

%                 figure(1)
%                 polarplot(segmentAngles, ones(1,length(segmentAngles)), '*')
%                 ax = gca;
%                 ax.ThetaDir = 'clockwise';
%                 ax.ThetaZeroLocation = 'top';
%                 hold on
%                 polarplot([0, anglemean], [0, vectorlengthmean])

            else
                anglemean = nan;
                meanvectorlength = nan;
            end    
            anglemeans = [anglemeans, anglemean];
            meanvectorlengths = [meanvectorlengths, meanvectorlength];
        end

        data(i).midSleepStatistics.anglemeans = anglemeans;
        data(i).midSleepStatistics.anglemeansX = cos(anglemeans);
        data(i).midSleepStatistics.anglemeansY = sin(anglemeans);
        data(i).midSleepStatistics.meanvectorlengths = meanvectorlengths;
        data(i).midSleepStatistics.daylighthours = getSlidingWindowAverage(data(i).daylightHours, windowSize, lag);
        data(i).midSleepStatistics.age = getSlidingWindowAverage(data(i).Age, windowSize, lag);
        data(i).midSleepStatistics.daylightsavingstart = getSlidingWindowAverage(data(i).daylightSavingOnsetWithin1Week, windowSize, lag) > 0;
        data(i).midSleepStatistics.daylightsavingstop = getSlidingWindowAverage(data(i).daylightSavingReversalWithin1Week, windowSize, lag) > 0;
    else
        data(i).midSleepStatistics = struct();
    end
end

