
A = ones(13) * 5;
%13*13 matrix,with all fives for input
A(2:12, 2:12) = 4;
A(3:11, 3:11) = 3;
A(4:10, 4:10) = 2;
A(5:9, 5:9) = 1;
A(6:8, 6:8) = 0;
% changing initial input to desired data
A(7,7) = NaN; 
%Changing the center to NaN