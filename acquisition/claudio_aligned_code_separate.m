clear all
close all
pkg load signal
format long

% graphics_toolkit('gnuplot')
global temps freq fcode code fs Nint codesic fcodesic pinvy possic oldpossic codesictmp sic % save time by avoiding unnecessary fixed parameter arguments
fs=10e6;
fcoder=2.5e6;
Nint=0;
OP=getenv('OP')
remote=getenv('remote')
ranging=getenv('ranging')
sic=getenv('sic');
datalocation=getenv('processing_dir')
codelocation=getenv('codelocation')
channel=getenv('channel')
codenum=getenv('codenum')  % loop through all codes
codesicnum=getenv('codesicnum')  % loop through all codes
fcenter=getenv('fcenter') 
ls=0.4;   % 260907 : 2 -> 0.4
affiche=0;

if (isempty(codelocation))  
   printf("missing codelocation\n");
   codelocation='/home/jmfriedt/codes/';
end
if (isempty(OP)) 
   OP=0;
   printf("missing OP %d\n",OP);
else
   OP=str2num(OP);
end
if (isempty(datalocation)) 
   datalocation='./';
   printf("missing datalocation %s\n",datalocation);
end
if (isempty(codenum)) 
   codenum=1;
   printf("missing codenum %d\n",codenum);
else
   codenum=str2num(codenum);
end 
if (isempty(codesicnum)) 
   codesicnum=1;
   printf("missing codesicnum %d\n",codesicnum);
else
   codesicnum=str2num(codesicnum);
end 
if (isempty(sic)) 
   sic=0;
   printf("missing SIC %d\n",sic);
else
   sic=str2num(sic);
end 
if (isempty(ranging)) 
   ranging=0;
   printf("missing ranging %d\n",ranging);
else
   ranging=str2num(ranging);
end 
if (isempty(remote)) 
   remote=0;
   printf("missing remote %d\n",remote);
else 
   remote=str2num(remote);
end 
if (isempty(channel)) 
   if ((remote==0)&&(ranging==0))
      channel=2; % lo = 2 ; re = 1
   else
      channel=1; % lo = 2 ; re = 1
   end
   printf("missing channel %d\n",channel);
else
   channel=str2num(channel);
end 
if (isempty(fcenter)) 
   if (OP==1)   % case remote
      fcenter=-100000; % -50 kHz
   else
      fcenter=100000;
   end
   if ((ranging==1) || ((ranging==0) && (remote==0))) % case ranging or loopback
      fcenter=0; % fcenter=0
   else
   end
   printf("missing fcenter %f\n",fcenter);
else
   fcenter=str2num(fcenter);
end 

if ((ranging==0)&&(remote==0))
df_threshold=2000;  % for 10 MS/s (was 200 for 5 MS/s)
else
df_threshold=200;   % for 10 MS/s (was 20 for 5 MS/s)
end

function k=search_df(d,k,df_threshold)
  global freq fcode temps fs
  kbon=0;
  d2=fftshift(abs(fft(d.^2))); % adjust for remote channel vs remote
  % ktmp=find(d2(k)>median(d2(k))*df_threshold);ktmp=ktmp+k(1)-1;
  ktmp=find(d2>median(d2)*df_threshold);
  kdiff=find(diff(ktmp)>1);
  % (ktmp)
  if (isempty(kdiff)==0)
     ktmp=[ktmp(1) ; ktmp(kdiff+1)];
  end
  % (ktmp)
  if ((length(ktmp)>0) && (length(ktmp)<10000) && (isempty(ktmp)==0))
     for kindex=1:length(ktmp);
        dftmp=freq(ktmp(kindex))/2
        lo=exp(-j*2*pi*dftmp*temps);
        y=d(1:length(fcode)).*lo;                       % frequency transposition
        ffty=fft(y);
        prnmap=abs(ifft(fcode.*conj(ffty)));            % xcorr
	[prnsig,b]=max(prnmap);
	prnmap(b-5:b+5)=0;
        prnvar=var(prnmap);
	snr=prnsig^2/prnvar
	if ((snr)>500) kbon=ktmp(kindex);end % detect of SNR>500
     end
  else
	  printf("failed to search freq: length(ktmp)=%d\n",length(ktmp));
  end
  if isempty(ktmp) kbon=NaN;end
  k=kbon;
end

function [xval,indice,correction,SNRr,SNRi,puissance,puissancecode,puissancenoise,indicesic,correctionsic,SNRsicr,SNRsici]=processing(d,df)
      global temps freq fcode code fs Nint codesic fcodesic pinvy possic oldpossic codesictmp sic
      % if (abs(df1(p))<(freq(2)-freq(1))) df1(p)=0;end;
      lo=exp(-j*2*pi*df*temps);         % coarse frequency offset
      y=d.*lo;                          % coarse frequency transposition
      ffty=fft(y);
%      prnmap=ifft(fcode.*conj(ffty));     % xcorr
%      [~,indice]=max(abs(prnmap));
%      xval=prnmap(indice);

      prnmap=fftshift(fcode.*conj(ffty));     % xcorr
      prnmap=[zeros(length(y)*(Nint),1) ; prnmap ; zeros(length(y)*(Nint),1)]; % interpolation to 3x samp_rate
      prnmap=(ifft(fftshift(prnmap)));  % back to time /!\ NO outer fftshift for 0-delay at left
      yint=zeros(length(y)*(2*Nint+1),1);
      yint(1:length(y)/2)=ffty(1:length(y)/2);
      yint(end-length(y)/2+1:end)=ffty(length(y)/2+1:end);
      yint=ifft(yint);
      codetmp=repelems(code,[[1:length(code)] ; ones(1,length(code))*(2*Nint+1)])'; % interpolate
      cm=1;
      for codeindex=1:length(code)*(2*Nint+1):length(prnmap)-length(code)*(2*Nint+1)+1
        [~,indice(cm)]=max(abs(prnmap(codeindex:codeindex+length(code)*(2*Nint+1)-1)));
        xval=prnmap(indice(cm)+codeindex-1);
        if ((indice(cm)+codeindex-1-1)>=1)
           xvalm1=prnmap(indice(cm)+codeindex-1-1);
        else
           xvalm1=prnmap(end);
        end
        if ((indice(cm)+codeindex-1+1)<length(prnmap))
           xvalp1=prnmap(indice(cm)+codeindex-1+1);
        else
           xvalp1=prnmap(1);
        end
        correction(cm)=(abs(xvalm1)-abs(xvalp1))/(abs(xvalm1)+abs(xvalp1)-2*abs(xval))/2;
% SNR computation
%      yf=fftshift(fft(y));
%      yint=[zeros(length(y)*(Nint),1) ; yf ; zeros(length(y)*(Nint),1)]; % interpolation to 3x samp_rate
%      yint=(ifft(fftshift(yint)));       % back to time /!\ outer fftshift for 0-delay at center
        yintmp=yint(codeindex:codeindex+length(code)*(2*Nint+1)-1);
%plot(angle(yintmp(1:2000))); 
%hold on
%plot(([codetmp(indice(cm)-1:end) ; codetmp(1:indice(cm)-2)])(1:2000));
        if (indice(cm)>2)
           yincode=[codetmp(indice(cm)-1:end) ; codetmp(1:indice(cm)-2)].*yintmp;
        else
	   if (exist('yincode')==0)
              yincode=codetmp.*yintmp;
	   end
        end
        SNRr(cm)=mean(real(yincode))^2/var(yincode);
        SNRi(cm)=mean(imag(yincode))^2/var(yincode);
        puissance(cm)=var(y);
        puissancecode(cm)=mean(real(yincode))^2+mean(imag(yincode))^2;
        puissancenoise(cm)=var(yincode);
if (sic==1)
%%% SIC
	SNRsic=abs(SNRr+j*SNRi);
	if (10*log10(SNRsic)>-30);
	   xcorrsic=ifft(fcodesic.*conj(ffty));
           [~,possic]=max(abs(xcorrsic));
	   possic=possic-1;
	   if (oldpossic!=possic)
             if (possic<length(codesic))
  	       codesictmp=[ codesic(possic+1:end) ; codesic(1:possic)];
	     end
             if (possic>1)
	       codesictmp=[ codesictmp [ codesic(possic:end) ; codesic(1:possic-1) ]];
	     end
             if (possic<length(codesic)-1)
	       codesictmp=[ codesictmp [ codesic(possic+2:end) ; codesic(1:possic+1) ]];
	     end
%	     codesictmp=[ codesictmp [ codesic(possic+3:end) ; codesic(1:possic+2) ]];
%	     codesictmp=[ codesictmp [ codesic(possic-1:end) ; codesic(1:possic-2) ]];
             pinvy=pinv(codesictmp);
	     oldpossic=possic;
	     printf("pinvy recalc\n");
	   end
	   weight=pinvy*y;
%   abs(weight)
	   ysic=y-codesictmp*weight;
%	   plot(abs(xcorr(y,codesic))); hold on; plot(abs(xcorr(ytmp,codesic))); hold off
           fftysic=fft(ysic);
           prnmapsic=fftshift(fcode.*conj(fftysic));     % xcorr
           prnmapsic=[zeros(length(ysic)*(Nint),1) ; prnmapsic ; zeros(length(ysic)*(Nint),1)]; % interpolation to 3x samp_rate
           prnmapsic=(ifft(fftshift(prnmapsic)));  % back to time /!\ NO outer fftshift for 0-delay at left
           yintsic=zeros(length(ysic)*(2*Nint+1),1);
           yintsic(1:length(ysic)/2)=fftysic(1:length(ysic)/2);
           yintsic(end-length(ysic)/2+1:end)=fftysic(length(ysic)/2+1:end);
           yintsic=ifft(yintsic);
           cm=1;
           for codeindex=1:length(code)*(2*Nint+1):length(prnmapsic)-length(code)*(2*Nint+1)+1
              [~,indicesic(cm)]=max(abs(prnmapsic(codeindex:codeindex+length(code)*(2*Nint+1)-1)));
              xvalsic=prnmapsic(indicesic(cm)+codeindex-1);
              if ((indicesic(cm)+codeindex-1-1)>=1)
                  xvalm1sic=prnmapsic(indicesic(cm)+codeindex-1-1);
              else
                  xvalm1sic=prnmapsic(end);
              end
              if ((indicesic(cm)+codeindex-1+1)<length(prnmapsic))
                  xvalp1sic=prnmapsic(indicesic(cm)+codeindex-1+1);
              else
                  xvalp1sic=prnmapsic(1);
	      end
           end
           correctionsic(cm)=(abs(xvalm1sic)-abs(xvalp1sic))/(abs(xvalm1sic)+abs(xvalp1sic)-2*abs(xvalsic))/2;
           yintmpsic=yintsic(codeindex:codeindex+length(code)*(2*Nint+1)-1);
           if (indice(cm)>2)
              yincodesic=[codetmp(indicesic(cm)-1:end) ; codetmp(1:indicesic(cm)-2)].*yintmpsic;
           else
              yincodesic=codetmp.*yintmpsic;
           end
           SNRsicr(cm)=mean(real(yincodesic))^2/var(yincodesic);
           SNRsici(cm)=mean(imag(yincodesic))^2/var(yincodesic);
        else
  	   indicesic=NaN;
	   correctionsic=NaN;
	   SNRsicr=NaN;
	   SNRsici=NaN;
	end
%%% end SIC
else
    indicesic=0; correctionsic=0; SNRsicr=0;SNRsici=0; 
end
	cm=cm+1;
      end
end

dirlist=dir([datalocation,'/*_',num2str(channel),'.bin']);
dirbit=dir([codelocation,'/n*.bin']);
oldpossic=0;
for dirnum=1:length(dirlist)
  nomin=dirbit(codenum).name
if (sic==1)
  nominsic=dirbit(codesicnum).name
end
  % OP=1, remote=0 or OP=0, remote=1 => even ; OP=0, remote=0 or OP=1, remote=1 => odd
  nom=strrep(dirlist(dirnum).name,'.bin','.mat');
  nomout=['code',num2str(codenum),'_',num2str(remote),'_',num2str(ranging),'_',nom];
%  if (remote==1)
%    nomout=['remoteclaudio',nom];
%    else if (ranging==1)
%      nomout=['rangingclaudio',nom];
%      else
%        nomout=['localclaudio',nom];
%      end
%  end
  nomoutgz=[nomout,'.gz'];
  if ((exist(nomout)==0)&&(exist(nomoutgz)==0)&&(dirlist(dirnum).bytes>fs*2*ls*2))
    f=fopen([codelocation,'/',nomin]);
    code=fread(f,inf,'int8');
    code=repelems(code,[[1:length(code)] ; ones(1,length(code))*round(fs/fcoder)]); % interpolate
    code=2*code-1;  % +1/-1
    fcode=fft(code');
    fclose(f);
    %%% SIC
if (sic==1)
    f=fopen([codelocation,'/',nominsic]);
    codesic=fread(f,inf,'int8');
    codesic=repelems(codesic,[[1:length(codesic)] ; ones(1,length(codesic))*round(fs/fcode)]); % interpolate
    codesic=2*codesic-1;  % +1/-1
    fclose(f);
end
    %%% end SIC
    dirlist(dirnum).name
    eval(["f=fopen('",datalocation,"/",dirlist(dirnum).name,"');"]);
    fseek(f,60*fs*2*2);
    p=1;
    pfreq=1;
    temps=[0:length(code)-1]'/fs;
    %%% SIC
if (sic==1)
    if (OP==0)
      lo50=exp(-j*2*pi*50000*temps);    % frequency offset
    else
      lo50=exp(+j*2*pi*50000*temps);    % frequency offset
    end
    codesic=codesic'.*lo50;
    fcodesic=fft(codesic);
end
    %%% end SIC
    freq=linspace(-fs/2,fs/2-fs/fs,fs*ls);
    printf("n\tdt1\tdf1\tP1\tSNR1\tdt2\tdf2\tP2\tSNR2\r\n");
    k=find((freq<fcenter+18000)&(freq>fcenter-18000));  % fcenter=0
    dold=[];
    moved=[];
    movedval=[];
    df_found=0;
    kbon=NaN;
    do
      d=fread(f,fs*2*ls,'int16');         % ls s
      longueur=length(d);
      if (longueur==fs*2*ls)              % ls s
        d=d(1:2:end)+j*d(2:2:end);
#        if (remote==1)        % vvv 0.5 Hz accuracy
	 if (df_found==0)
	   kbon=search_df(d,k,df_threshold);
	   if ((kbon!=0) && (isnan(kbon)==0)) df_found=1;end
	   fclose(f);
           eval(["f=fopen('",datalocation,"/",dirlist(dirnum).name,"');"]);
           d=fread(f,fs*2*ls,'int16');         % ls s
           d=d(1:2:end)+j*d(2:2:end);
	 end
#        else                  % vvv 0.5 Hz accuracy
#           d2=fftshift(abs(fft(d(3-channel:2:end).^2))); % adjust for local channel vs remote
#           d=[dold ; d(3-channel:2:end)];                % adjust for local channel vs remote
#        end

if (df_found==1)
        d=[dold ; d(1:end)];                % adjust for remote channel vs remote
        d2=fftshift(abs(fft(d(1:end).^2))); % adjust for remote channel vs remote
        [~,df(pfreq)]=max(d2(kbon-3:kbon+3));df(pfreq)=df(pfreq)+kbon-3-1;df(pfreq)=freq(df(pfreq))/2;df(pfreq)
        dindex=1;
        do
          dpart=d(round(dindex):round(dindex)+length(fcode)-1);dpart=dpart-mean(dpart);
          [xval1(p),indice1(p),correction1(p),SNR1r(p),SNR1i(p),puissance1(p),puissancecode,puissancenoise,indice1sic(p),correction1sic(p),SNR1sicr(p),SNR1sici(p)]=processing(dpart,df(pfreq));
          indice1(p)=round((indice1(p)/(2*Nint+1)));
          if (10*log10(SNR1i(p)+SNR1r(p))>-30)
             if (((indice1(p)>43)&&(indice1(p)<length(code)/2)) || ((indice1(p)<length(code)-2)&&(indice1(p)>length(code)/2)))
  printf("MOVED %d\n",indice1(p));
  moved=[moved p];
  movedval=[movedval indice1(p)+1];
                if ((dindex-indice1(p)+1)<0) 
                   dindex=dindex+length(fcode);
                end 
                dindex=dindex-(indice1(p))+21; % 230802
                dpart=d(round(dindex):round(dindex)+length(fcode)-1); dpart=dpart-mean(dpart); % measurement
                [xval1(p),indice1(p),correction1(p),SNR1r(p),SNR1i(p),puissance1(p),puissancecode,puissancenoise,indice1sic(p),correction1sic(p),SNR1sicr(p),SNR1sici(p)]=processing(dpart,df(pfreq));
             end
  % figure; plot(temps,conv(angle(y.*code'),ones(100,1)/100)(50:end-50),'.');
  % xlabel('time (s)');  ylabel('arg(code.*data) (s)')
          end
          printf("%d\t%.12f\t%.3f\t%.1f\t%.1f\t%.12f\t%.1f\r\n",p,(indice1(p)-1+correction1(p))/fs/(2*Nint+1),df(pfreq),10*log10(puissance1(p)),10*log10(SNR1i(p)+SNR1r(p)),(indice1(p)-1+correction1sic(p))/fs/(2*Nint+1),10*log10(SNR1sici(p)+SNR1sicr(p)))
          p=p+1;
          dindex=dindex+length(fcode);
        until (dindex+length(fcode)-1>length(d))
end
      end
      if (exist('dindex'))
        if (dindex<length(d)) 
           dold=d(round(dindex):end);
        else dold=[];
        end
  %    if (length(dold)>0) length(dold)
  %       end
        pfreq=pfreq+1;
      end
    until ((longueur<length(fcode)*2*ls) || (isnan(kbon)==1) || (kbon==0));  % ls s
    fclose(f)
    if (isnan(kbon)==0)
      eval(['save -mat ',nomout,' corr* df indic* SNR* code puissan* xval* moved*']);
    end
    clear corr* df indic* p SNR* puissa* xval*
  else
    printf("%s already done\n",nomout);
  end
  ddir=dir(['code*',nom(1:end-6),'*']);
  if (length(ddir)>=3)
    eval(['system(''mv ',datalocation,dirlist(dirnum).name,' /data/donetw/'')']);
  end
end
