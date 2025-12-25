username=input('Choose a user name:','s');
while true
    password=input('Choose a password:','s');
    repeat_password=input('confirm your password:','s');
    if strcmp(password,repeat_password)
        disp('password confirmed!');
        disp('You can now login to your account');
    break;
    else
        disp('Passwords do not match. Try again.')
    end
end 
while true
    login_username = input('Enter your username to login: ', 's');
    login_password = input('Enter your password to login: ', 's');
    
    if strcmp(login_username, username) && strcmp(login_password, password)
        disp('Login successful! Welcome to your account.');
        break;
    else
        disp('Incorrect username or password. Please try again.');
    end
end