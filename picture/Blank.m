%% lesson 7 working with pictures
pic = imread ("1.png"); % imread for uploading pictures
figure
imshow(pic)  % imshow for displaying pictures
graypic=rgb2gray(pic);
figure
imshow(graypic)
resizedpic=imresize(graypic,[200,200]);% imsize for resizing pictures
figure
imshow(resizedpic)
figure
subplot(1,2,1) % using subplot to display pictures side by side
imshow(resizedpic)
subplot(1,2,2)
imshow(graypic)
cropped2=imcrop(pic,[0,0,100,50]); % imcrop for cropping pictures
cropped3=imcrop(pic,[417-100,418-50,100,50]);
figure
subplot(2,2,1)
imshow(pic)
subplot(2,2,2)
imshow(cropped1)
subplot(2,2,3)
imshow(cropped2)
subplot(2,2,4)
imshow(cropped3)
%% noisy pictures
noisy1= imnoise(graypic,"gaussian",0.5);% imnoise for making pictures noisy
noisy2= imnoise(graypic,"salt & pepper",0.5);
figure
subplot(1,2,1)
imshow(noisy1)
subplot(1,2,2)
imshow(noisy2)
%% white noise
whitenoise=randi([0,255],500,500); % random numbers for pixels
whitenoise1=uint8(whitenoise); 
imshow(whitenoise1)

noise=randi([0,255],500,500,3); 
noise1=uint8(noise); 
imshow(noise1)
imwrite(noise1 ,"noise.jpg")
%% saving pics or variables
a=10;
b=20;
c=0;
save("varz")
clear
load('varz.mat')
save('varz1',"a")
save('varz2',"a","c")
%% adding to path
path= [cd,'\pics'];
addpath(path)
pic1=imread([cd,'\1.png']); % the complete address for a pic
pic2=imread([path,'\1.png']); % the complete address for a pic
figure
subplot(1,2,1)
imshow(pic1)
subplot(1,2,2)
imshow(pic2)
%% 
path= [cd,'\pics'];
addpath(path)
files=dir(path);
files=files(3:end);
npic=length(files);
for i=1:npic
    pic=imread([path,'\',files(i).name]);
    figure
    imshow(pic)
end
