function[randmat,sumresult]=Sotoudemehr4_func(usercode,matsize,targetcolumn)
randmat=randi([1,10],matsize(1),matsize(2));
targetColumnValues = randmat(:, targetcolumn);
targetColumnValues(targetColumnValues == min(targetColumnValues)) = [];
sumresult= sum(targetColumnValues);
  fprintf('Sum of scores of subject with code %s is %d\n', usercode, sumresult);
end
