debutstring="17957";
go_1s_OP_vsLTFB
debut_min=min(ladate);
debut_max=max(ladate);
figure(1)
subplot(311);plot(ladate,mod(resmean25,50),'linewidth',2);legend('OP vs LTFB');ylabel('delay (ns)')
%%%% SNR
figure(2)
m=min(length(ladate),length(snrop));
subplot(311);plot(ladate(1:m),snrop(1:m),'linewidth',2);legend('OP @ LTFB');hold on
m=min(length(ladate),length(snrlt));
subplot(312);plot(ladate(1:m),snrlt(1:m),'linewidth',2);legend('LTFB @ OP');hold on

go_1s_code4_vsLTFB
if min(ladate)<debut_min debut_min=min(ladate);end
if max(ladate)>debut_max debut_max=max(ladate);end
figure(1)
subplot(312);plot(ladate,mod(resmean25,50),'linewidth',2);legend('SP vs LTFB');ylabel('delay (ns)')
%%%% SNR
figure(2)
m=min(length(ladate),length(snrlt));
subplot(312);plot(ladate(1:m),snrlt(1:m),'linewidth',2);legend('LTFB @ OP','LTFB @ SP');
m=min(length(ladate),length(ltsnrranging));
subplot(312);plot(ladate(1:m),ltsnrranging(1:m),'linewidth',2);legend('LTFB @ OP','LTFB @ SP','LTFB @ LTFB');ylabel('C/N0 (dB.Hz)')
m=min(length(ladate),length(snrsp));
subplot(313);plot(ladate,snrsp,'linewidth',2);legend('SP @ LTFB');hold on
m=min(length(ladate),length(spsnrranging));
subplot(313);plot(ladate(1:m),spsnrranging(1:m),'linewidth',2);legend('SP @ LTFB','SP @ SP');hold on

go_1s_code4_vsOP
if min(ladate)<debut_min debut_min=min(ladate);end
if max(ladate)>debut_max debut_max=max(ladate);end
figure(1)
subplot(313);plot(ladate,mod(resmean25,50),'linewidth',2);legend('SP vs OP');ylabel('delay (ns)')
xlabel('MJD (days)')
xlim([debut_min debut_max])
subplot(311)
xlim([debut_min debut_max])
subplot(312)
xlim([debut_min debut_max])

figure(2)
m=min(length(ladate),length(snrop));
subplot(311);plot(ladate,snrop,'linewidth',2);legend('OP @ LTFB','OP @ SP');
m=min(length(ladate),length(opsnrranging));
subplot(311);plot(ladate,opsnrranging,'linewidth',2);legend('OP @ LTFB','OP @ SP','OP @ OP');ylabel('C/N0 (dB.Hz)')
xlim([debut_min debut_max])
ylim([50 62]+2)
subplot(313);plot(ladate,snrsp,'linewidth',2);legend('SP @ LTFB','SP @ SP','SP @ OP');ylabel('C/N0 (dB.Hz)')
xlim([debut_min debut_max])
ylim([50 62]+2)
xlabel('MJD (days)')
subplot(312);
xlim([debut_min debut_max])
ylim([50 62]+2)


