%% Bayesian Change Detection Task - Improved with Variable Change Points
clc; clear; close all;

%% تنظیمات تسک
numTrials = 50;          % تعداد کل ترایال‌ها
numSamples = 5;          % تعداد اعدادی که کاربر در هر trial می‌بیند
baseChangePoints = [15 30 45]; % نقاط پایه تغییر میانگین
changeSD = 2;            % انحراف معیار برای جابجایی نقاط تغییر
means = [30 70 50 90];   % میانگین‌ها (بین 10 تا 100)
sigma = 10;              % انحراف معیار تولید اعداد
timeLimit = 15;           % محدودیت زمان برای هر ترایال (ثانیه)

%% ایجاد نقاط تغییر با کمی تصادف
meanChangePoints = round(baseChangePoints + round(normrnd(0, changeSD, size(baseChangePoints))));
meanChangePoints = max(meanChangePoints,1); % مطمئن شو کمتر از 1 نیست
fprintf('Change points (variable): %s\n', mat2str(meanChangePoints));

%% ایجاد ماتریس برای ذخیره داده‌ها
allSamples = zeros(numTrials, numSamples);
userGuesses = nan(numTrials,1); % nan اگر پاسخی داده نشود
trueMeans = zeros(numTrials,1); % ذخیره میانگین واقعی هر trial
errors = nan(numTrials,1);      % خطای هر ترایال

%% اجرای ترایال‌ها
currentMeanIndex = 1;    
for t = 1:numTrials
    % تغییر میانگین در Change Point
    if ismember(t, meanChangePoints)
        currentMeanIndex = currentMeanIndex + 1;
    end
    currentMean = means(currentMeanIndex);
    trueMeans(t) = currentMean; % ذخیره میانگین واقعی
    
    % تولید نمونه‌ها (محدوده 10 تا 100)
    samples = round(normrnd(currentMean, sigma, [1, numSamples]));
    samples = max(min(samples,100),10); % محدود کردن بین 10 تا 100
    allSamples(t,:) = samples;
    
    % نمایش نمونه‌ها به کاربر
    fprintf('Trial %d: Numbers = ', t);
    fprintf('%d ', samples);
    fprintf('\n');
    
    % گرفتن حدس کاربر با محدودیت زمانی
    try
        tic;
        guess = input(['Guess the mean (You have ' num2str(timeLimit) ' seconds): ']);
        elapsed = toc;
        if elapsed > timeLimit
            fprintf('Time exceeded! Trial skipped.\n');
            userGuesses(t) = NaN;
            errors(t) = NaN;
        else
            userGuesses(t) = guess;
            errors(t) = abs(guess - currentMean); % خطای ترایال
        end
    catch
        fprintf('No response! Trial skipped.\n');
        userGuesses(t) = NaN;
        errors(t) = NaN;
    end
    
    fprintf('-----------------------------------\n');
end

%% ذخیره داده‌ها
save('task_data.mat', 'allSamples', 'userGuesses', 'trueMeans', 'meanChangePoints', 'errors');

%% تحلیل: محاسبه میانگین خطای کاربر
meanError = nanmean(errors);
fprintf('Mean absolute error across trials: %.2f\n', meanError);

%% پلات حدس‌ها و میانگین واقعی
figure;
plot(1:numTrials, trueMeans, '-o','LineWidth',2,'DisplayName','True Mean');
hold on;
plot(1:numTrials, userGuesses, '-x','LineWidth',2,'DisplayName','User Guess');
xlabel('Trial');
ylabel('Value');
title('Comparison of User Guess vs True Mean');
legend;
grid on;
