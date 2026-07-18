fs = 4500000;
t = 0:1/fs:1;
f0 = 5000;

y = zeros(size(t));

for index = 1:2:400
    term = (4/pi) * (1/index) * sin(2*pi*f0*index*t);
    y = y + term;
end

samples_to_plot = round(5 * (fs/f0)); 
plot(t(1:samples_to_plot), y(1:samples_to_plot));
title('5 kHz Square Wave (Fourier Series)');
xlabel('Time (s)');
ylabel('Amplitude');
grid on;