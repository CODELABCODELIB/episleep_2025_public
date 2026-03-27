function averageValues = getSlidingWindowAverage(dataArray, windowSize, lag)
% CALCULATESLIDINGWINDOWAVERAGE Computes the average values of a given data 
% array over a sliding window with a specified window size and lag.
%
%   averageValues = calculateSlidingWindowAverage(dataArray, windowSize, lag)
%   calculates the average values over the sliding window for the input 
%   data array 'dataArray'. The sliding window is defined by the parameters 
%   'windowSize' (the number of elements in each window) and 'lag' (the 
%   distance between the start of consecutive windows).
%
%   Input:
%   - dataArray: A numeric array (e.g., daylight hours or age) to compute averages for.
%   - windowSize: The size of the sliding window (number of data points in each window).
%   - lag: The lag between consecutive windows (distance between the starting points of windows).
%
%   Output:
%   - averageValues: An array of averages computed for each sliding window.

% Calculate the number of windows
numWindows = floor((length(dataArray) - windowSize) / lag) + 1;

% Preallocate the output array for efficiency
averageValues = zeros(1, numWindows);

% Process each window
for j = 1:numWindows
    startIdx = (j - 1) * lag + 1;  % Start index of the current window
    endIdx = startIdx + windowSize - 1;  % End index of the current window
    
    % Calculate the average of the data within the current window
    averageValues(j) = mean(dataArray(startIdx:endIdx));
end

end

