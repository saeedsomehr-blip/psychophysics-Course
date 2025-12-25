bai = input('Enter your BAI score (Anxiety): ');
bdi = input('Enter your BDI-II score (Depression): ');
 
if bai > 26
    disp('→ Person must enter Intervention Protocol 1');
end

if bdi > 30
    hasThoughts = input('Do you have suicidal thoughts? (yes/no): ', 's');
    hasAttempt = input('Have you ever attempted suicide? (yes/no): ', 's');
    
    if strcmpi(hasAttempt, 'yes')
        disp('→ Person enters Intervention Protocol 2 ');
    elseif strcmpi(hasThoughts, 'yes')
        disp('→ Person enters Intervention Protocol 3 ');
    else
        disp('→ Person enters Intervention Protocol 4 ');
    end
end
