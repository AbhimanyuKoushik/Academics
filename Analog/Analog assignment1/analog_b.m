fs = 4500000;
t = 0:1/fs:1;
f0 = 5000;
y = zeros(size(t));

for index = 1:2:400
    term = (4/pi) * (1/index) * sin(2*pi*f0*index*t);
    y = y + term;
end

amplified_y = Amplifier(y, fs);

samples_to_plot = round(5 * (fs/f0)); 

plot(t(1:samples_to_plot), amplified_y(1:samples_to_plot));
hold on
plot(t(1:samples_to_plot), y(1:samples_to_plot), '-');
hold off

title('Amplified Signal (FFT Method)')
xlabel('Time (s)')
ylabel('Amplitude')
grid on

function signal_out = Amplifier(signal_in, fs)
    N = length(signal_in);
    fourier_transform = fft(signal_in);
    
    f = (0:N-1) * (fs/N);
    f_mag = f;
    f_mag(f > fs/2) = fs - f(f > fs/2);
    gain = zeros(size(f));
    
    gain(f_mag <= 10000) = 1;
    gain(f_mag > 10000 & f_mag <= 50000) = 5;
    gain(f_mag > 50000 & f_mag <= 200000) = 2;
    gain(f_mag > 200000 & f_mag <= 1000000) = 1;
    gain(f_mag > 1000000 & f_mag <= 2000000) = 0.3;
    gain(f_mag > 2000000) = 0;
    
    signal_out = real(ifft(fourier_transform .* gain));
end