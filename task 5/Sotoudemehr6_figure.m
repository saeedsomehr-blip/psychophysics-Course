% Task 1
x = rand(1, 200);
y = rand(1, 200);
figure;
subplot(2,1,1);        
plot(x, 'b');          
title('Line x');       
subplot(2,1,2);        
scatter(x, y, 'filled');       
title('Scatter x and y');     
xlabel('x Probability');   
ylabel('y Probability');     
%% Task 2 part 1
pic=imread("تکلیف 6\1.jpg");
graypic=rgb2gray(pic);
figure
subplot(1,2,1)
imshow(pic)
subplot(1,2,2)
imshow(graypic)
%% Task 2 part 2
croppedpic=imcrop(graypic,[0,0,100,100]);
noisypic= imnoise(graypic,"gaussian",0.5);
figure
subplot(1,2,1)
imshow(graypic)
subplot(1,2,2)
imshow(croppedpic)
imwrite(noisypic,"noise.jpg")
%% task 2 part 3
x=10;
y=20;
save("var",'x')
clear
load('var.mat')

