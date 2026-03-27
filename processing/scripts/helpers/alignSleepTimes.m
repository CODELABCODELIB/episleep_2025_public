function sleepInfo = alignSleepTimes(sleepdata, tappID)
% ALIGNSLEEPTIMES Aligns and consolidates sleep data for a single participant.
%
%   sleepInfo = alignSleepTimes(sleepdata, tappID)
%
%   Extracts sleep durations, onset times, tap counts, and taps during sleep
%   for the specified participant from the raw sleep data structure. Aligns
%   all time series to a common daily grid anchored at 15:00 UTC on the day
%   of the first night, handling edge cases where the first sleep onset falls
%   before 15:00. Matches tap count data to sleep estimation dates and
%   attempts to resolve misalignments by trimming leading entries. Checks for
%   gaps or duplicates in the resulting time series.
%
%   Input:
%       sleepdata - struct containing per-participant subfields keyed by
%                   tappID, including:
%                     .ContSleep_<tappID>.dx       - sleep durations (hours)
%                     .ContSleep_<tappID>.ddayutc  - sleep onset timestamps (POSIX ms)
%                     .TapSub_<tappID>             - presence indicates valid participant
%                     .TapFractureSleep_<tappID>   - cell array of tap timestamps during sleep
%                     .TapCount_<tappID>.TimeU     - datetime vector of tap count dates
%                     .TapCount_<tappID>.Usage     - daily tap counts
%       tappID   - numeric participant identifier
%
%   Output:
%       sleepInfo - struct with fields (empty struct if participant not found):
%                     .sleepDuration          - vector of sleep durations (hours)
%                     .dayBeforeSleep         - vector of daily 15:00 anchors (POSIX ms)
%                     .sleepTime              - vector of sleep onset times (POSIX ms)
%                     .wakeTime               - vector of wake times (POSIX ms)
%                     .tapCountsDayBeforeSleep - vector of daily tap counts
%                     .tapsDuringSleep        - cell array of tap timestamps during sleep

sleepInfo = struct();

if isfield(sleepdata,(['TapSub_', num2str(tappID)]))
    sleepDurations = sleepdata.(['ContSleep_', num2str(tappID)]).dx;
%     sleepDurations(sleepDurations > 12) = nan;

    sleepDurationsTimestamp = sleepdata.(['ContSleep_', num2str(tappID)]).ddayutc;
    
    firstNightOnset = datetime(sleepDurationsTimestamp(1)/1000, 'ConvertFrom', 'posixtime');
    firstNight1500 = datetime(year(firstNightOnset), month(firstNightOnset), day(firstNightOnset), 15, 0, 0);
    if firstNightOnset < firstNight1500  % if the sleep onset is earlier than 15:00 on that day (e.g. 01:30)
        if hour(firstNightOnset) > 6
            disp(['TappID ', num2str(tappID), ': first night onset between 6:00 and 15:00. Trying to fix...'])
            if minute(firstNightOnset) == 0 && second(firstNightOnset) == 0 && isnan(sleepDurations(1))
                disp('Unsuccessful first night estimation. Taking 15:00 of the same day.')
            elseif all(days(diff(dateshift(datetime(sleepDurationsTimestamp(1:10)/1000, 'ConvertFrom', 'posixtime'), 'start', 'day'))) == 1)
                disp('Safe to assume that day of first night estimation is good starting point. Taking 15:00 of the same day.')
            else
                error('First night onset between 6:00 and 15:00, could not fix!')
            end
        else
            firstNight1500 = firstNight1500 - days(1);  % then take day before
        end
    end

    dayBeforeSleepFirst = posixtime(firstNight1500) * 1000;
    dayBeforeSleep = dayBeforeSleepFirst + (0:length(sleepDurations)-1)*1000*60*60*24;
    
    sleepDurationsTimestamp(isnan(sleepDurations)) = nan;

    % Add taps during sleep
    if isfield(sleepdata,(['TapFractureSleep_', num2str(tappID)]))
        tapsDuringSleep = sleepdata.(['TapFractureSleep_', num2str(tappID)]);
        if length(tapsDuringSleep) ~= length(sleepDurations)
            error('Unequal!!')
        end
    else
        disp(['TapFractureSleep ', num2str(tappID), ' does not seem to exist. Continuing...'])
        tapsDuringSleep = [];
    end

    % Add tapcounts
    tapCountsData = sleepdata.(['TapCount_', num2str(tappID)]);

    onlyDatesTapCounts = dateshift(tapCountsData.TimeU', 'start', 'day');
    onlyDatesSleepDurations = dateshift(datetime(dayBeforeSleep/1000, 'ConvertFrom', 'posix'), 'start', 'day');

    [member, idx] = ismember(onlyDatesTapCounts, onlyDatesSleepDurations);
    tapCounts = tapCountsData.Usage(member)';

    if length(tapCounts) ~= length(sleepDurations)
        disp(['TappID ', num2str(tappID), ': Unequal amount of sleep estimations and tap counts. Trying to fix...'])
        if idx(1) > 1
            disp(['First ', num2str(idx(1)), ' tap counts missing. Removing first sleep estimation(s)'])
            sleepDurations = sleepDurations(idx(1):end);
            dayBeforeSleep = dayBeforeSleep(idx(1):end);
            sleepDurationsTimestamp = sleepDurationsTimestamp(idx(1):end);
            tapsDuringSleep = tapsDuringSleep(idx(1):end);
        else
            error('could not fix')
        end
    end

    % Check for unwanted duplicates or gaps
    if not(sum(diff((dayBeforeSleep-dayBeforeSleep(1))/1000/3600/24))+1 == length(sleepDurations))
        fprintf(['Gaps or duplicates in sleepDurations for tappID ', num2str(tappID)])
    end

    % collect in struct
    sleepInfo.sleepDuration = sleepDurations;
    sleepInfo.dayBeforeSleep = dayBeforeSleep;
    sleepInfo.sleepTime = sleepDurationsTimestamp;
    sleepInfo.tapCountsDayBeforeSleep = tapCounts;
    sleepInfo.tapsDuringSleep = tapsDuringSleep;

    % calulcate wake time
    sleepInfo.wakeTime = sleepDurationsTimestamp + sleepDurations*60*60*1000;
else
    sleepInfo = struct();
end
end

