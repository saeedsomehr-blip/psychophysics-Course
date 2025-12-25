%Q2
colors = randi([0, 255], 10, 3);
%%
%Q3
images = 1:8;
random_order = images(randperm(length(images)));
repeat=repelem(random_order, 3); 
%%
%Q4
username = input('Enter your username: ', 's'); 
password1 = input('Enter your password: ', 's'); 
password2 = input('Re-enter your password: ', 's'); 

if strcmp(password1, password2) 
    fprintf('Password confirmed successfully!\n');
else
    fprintf('Error: Passwords do not match!\n');
end

