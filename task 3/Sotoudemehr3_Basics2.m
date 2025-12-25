load('ClassScores.mat');
homework1 = scores(:,1) * (1/20);
homework2 = scores(:,2) * (1/20);
mid1 = scores(:,3) * (5/20);
mid2 = scores(:,4) * (5/20);
finalExam = scores(:,5) * (8/20);
finalScores = homework1 + homework2 + mid1 + mid2 + finalExam;
adjustedScores = finalScores;
fixedbonus= 1;
adjustedScores(finalScores >= 10);
adjustedScores(finalScores >= 10) + fixedbonus;
passedScores = adjustedScores(adjustedScores > 10);
numPassed = length(passedScores);            
meanPassed = mean(passedScores);             
studentsPassed = std(passedScores);               
fprintf('Number of passed students: %d\n',numPassed);
fprintf('mean of passed scores:%.2f\n', meanPassed);
fprintf('Standard deviation of passed scores: %.2f\n', studentsPassed)