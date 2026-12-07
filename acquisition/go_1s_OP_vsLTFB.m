clear -x debut*

dl = dir ('OP/lo*gz');
dlcode=dir('OP/code2_0_0*gz');
dl=[dl ; dlcode];
for m=1:length (dl) 
  % if strfind (dl (m).name, "io1776462")      % 18/04 @ 0h0 = MJD1148
  if strfind (dl (m).name, debutstring)      % 18/04 @ 0h0 = MJD1148
     printf("%d\n",m)
     debut=m
     break
  end
end
%debut=1

N=1;
affiche=0
gen_1s=0;
nfig=1;
printname=0;

% https://kotetsu1701.com/blog/programing-language-octave/
pkg load nan

% Julian Day
function julian = julianDay(year, month, day)
  branch = year + (month - 1.0) / 12.0 + day / 365.25;
  if (floor(month) < 3)
      month = month + 12.0;
      year = year - 1.0;
  endif

  if (branch >= 1582.78)
     julian = floor(year * 365.25) + floor(year / 400.0) - floor(year / 100.0) + floor(30.59 * (month - 2.0)) + day + 1721088.5;
  elseif (branch >= 0.0)
     julian = floor(year * 365.25) + floor(30.59 * (month - 2.0)) + day + 1721086.5;
  elseif (year < 0.0)
     julian = sign(year) * floor(abs(year) * 365.25) + floor(30.59 * (month - 2.0)) + day + 1721085.5;
  end
end

% JulianToDate
function [year, month, day] = julianToDate(julian)
    T = [31 28 31 30 31 30 31 31 30 31 30 31];

    jj = julian - 2400000.5;
    year = floor(0.0027379093 * (julian - 2400000.5) + 1858.877);
    month = 1.0;
    day = 0.0;

    julian = julianDay(year, month, day);

    r2 = jj - (julian - 2400000.5);
    if (mod(year, 4.0) == 0 && mod(year, 100.0) ~= 0 || mod(year, 400.0) == 0)
        T(1, 2) = 29
    endif

    r1 = 0.0;
    m = 1;
    while (m < 13)
        if (floor(r2) - r1 - T(1, m) <= 0)
            break;
        endif
        r1 = r1 + T(1, m);
        m = m + 1;
    endwhile

    month = m;
    day = r2 - r1;
    T(1, 2) = 28;

    if (month == 13)
        year = year + 1.0;
        month = month - 12.0;
    endif
end

Nremove=11;%  number of removed samples at beginning = ranging delay multiples of 25 ms
Nremove=13;%  number of removed samples at beginning = ranging delay multiples of 25 ms
p=1;
for ll=debut:length(dl)-1
% for ll=length(dl)-700:length(dl)
%% OP loopback
dl(ll).name
  if (printname==1)
    printf("OP/%s ",dl(ll).name); % strrep(dl(ll).name,'localclaudio',''));
  end
  clear xval1 indice1 correction1 fs
  eval(['load OP/',dl(ll).name]);
  if (exist('fs')==0) fs=5e6;N=1; else N=0;end
  fsrem(p)=fs;
  if (dl(ll).name(1)=='l')
    fractionop=str2num(dl(ll).name(24:40)); % localclaudio1775540731_1775541067.496429477_2.mat.gz
  else
    fractionop=str2num(dl(ll).name(22:38)); % code2_0_0_1789225411_1789225747.495307436_2.mat.gz
  end
  if exist('xval1')   % detect beginning and end of recording on loopback
    koplo=find(abs(xval1)>max(abs(xval1))/2);
    kk=find(diff(koplo)>1);
    if (isempty(kk)==0)
       koplo=koplo(Nremove:kk(1));
    else
       koplo=koplo(Nremove:end-1); % 25 ms/code => remove first 275 ms
    end
    oplo=indice1(koplo)+correction1(koplo)/(2*N+1);
    oplo=oplo/fs*1e9;
    loplo(p)=length(oplo);
    xval1oplo=xval1(koplo);
  
    % sample loss at OP loopback
    kk=find(abs(diff(oplo))>2);  % 2 ns jump in loopback !
    if (isempty(kk)==0)
       if (kk(1)>1)
          kk=kk(1);
          printf("Sample loss at %d ",kk);
          if (kk>1)
            oplo=oplo(1:kk-1);
          end
       end
    end
    if (length(oplo)>102)
      if (dl(ll).name(1)=='l')
         nom=strrep(strrep(dl(ll).name,'local','remote'),'_2','_1');
     else
         nom=strrep(strrep(dl(ll).name,'code2_0_0','code1_1_0'),'_2','_1');
     end
     nomoptmp=dir(['OP/',nom(1:19),'*']);
     if (isempty(nomoptmp)==0)
       nomoptmp=nomoptmp(1).name;
     else
       nomoptmp="absent";
     end
%% OP remote
      if (exist(['OP/',nomoptmp])==2)
        if (printname==1)
          printf("OP/%s ",nomoptmp); % strrep(dl(ll).name,'remoteclaudio',''))
        end
        clear xval1 indice1 correction1
        eval(['load OP/',nomoptmp]);
        if (exist('xval1'))
          if (dl(ll).name(1)=='l')      % no longer with code*
            xval1=xval1(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
            indice1=indice1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
            correction1=correction1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
            SNR1r=SNR1r(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
            SNR1i=SNR1i(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
          end
          xval1=xval1(koplo);
          powop(p)=median(abs(xval1));
          kkk=find(abs(xval1)>max(abs(xval1))/2);
          kkkk=find(diff(kkk)>1);
          if (isempty(kkkk)==0)
            printf("no useful measurement in file %d\n",ll);
            k=koplo(1:kkkk(1));
            if kkkk(1)<length(oplo)
              printf("OPlo truncated by OPre %d\n",length(oplo)-kkkk(1));
              oplo=oplo(1:kkkk(1));
            end
          end
  
          opre=indice1(koplo)+correction1(koplo)/(2*N+1);
          opre=opre/fs*1e9;
          if (exist('indice1sic'))
             opresic=(indice1sic(koplo)+correction1(koplo))/(2*N+1);
             opresic=opresic/fs*1e9;
             opresic=opresic(1:length(oplo));
          end
          lopre(p)=length(opre);
          if (length(opre)!=length(oplo)) printf("OP length diff %d\n",length(opre)-length(oplo));end
          opre=opre(1:length(oplo));
          snrop(p)=median(10*log10(abs(SNR1r(koplo)+SNR1i(koplo))*fs));
%% LTFB loopback
          nom=dir(['LTFB/*',dl(ll).name(12:19),'*']);  % change 260913
          if (isempty(nom))
            printf("%s not found in LTFB\n",dl(ll).name(1:21));
          else
          if (nom(1).name(1)!='r')               % if remote or ranging is selected when local is absent
%            printf("LTFB/%s ",strrep(dl(ll).name,'remoteclaudio',''))
            nom=nom(1).name;    % local and code1_0_0 are always the 1st to appear => no valid for another station? 260912
            if (nom(1)=='l') fractionlt=str2num(nom(24:40));   % localclaudio1775540731_1775541067.496429477_2.mat.gz
                             tmp=str2num(nom(13:22));
            end
            if (nom(1)=='c') fractionlt=str2num(nom(22:38));   % code1_0_0_1789285531_1789285868.494847359_2.mat.gz
                             tmp=str2num(nom(11:20));
            end
            tmp=datevec(tmp/86400+datenum('1/1/1970','mm/dd/yyyy'));
            tmp=julianDay(tmp(1),tmp(2),tmp(3)+(tmp(4)+tmp(5)/60+tmp(6)/3600)/24)-2400000.5; % +0.5-8.4e-2; % JMF +0.5
            ladate(p)=tmp;
            if (printname==1)
               printf(" -> LTFB/%s ",nom); % strrep(strrep(nom,'localclaudio',''),'code1_0_0',''));
            end
            clear xval1 indice1 correction1
            eval(['load LTFB/',nom]);
            if (exist('xval1'))
              kltlo=find(abs(xval1)>max(abs(xval1))/2);
              kk=find(diff(kltlo)>1);
              if (isempty(kk)==0)
                kltlo=kltlo(Nremove:kk(1))
              else
                kltlo=kltlo(Nremove:end-1); % 25 ms/code => remove first 275 ms
              end
              ltlo=indice1(kltlo)+correction1(kltlo)/(2*N+1);
              lltlo(p)=length(ltlo);
              ltlo=ltlo/fs*1e9;
              xval1ltlo=xval1(kltlo);
%% LTFB remote
              if (nom(1)=='l')
                 nomre=strrep(nom,'local','remote');
                 nomre=dir(['LTFB/',nomre(1:21),'*']);
              else
                 nomre=strrep(nom,'code1_0_0','code2_1_0');
                 nomre=dir(['LTFB/',nomre(1:19),'*']);
              end
              if length(nomre)>0
                nomre=nomre.name;
                if (printname==1)
                  printf(" %s ",nomre);
                end
                clear xval1 indice1 correction1
                eval(['load LTFB/',nomre]);
                if (exist('xval1'))
                  if (nom(1)=='l')          % no longer with code*
                    xval1=xval1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
                    indice1=indice1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
                    correction1=correction1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
                    SNR1r=SNR1r(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
                    SNR1i=SNR1i(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
                  end
                  if max(kltlo)<length(xval1)
                    xval1=xval1(kltlo);
                  end
                  kkk=find(abs(xval1)>max(abs(xval1))/2);
                  kkkk=find(diff(kkk)>1);
                  if (isempty(kkkk)==0)
                    kltlo=kltlo(1:kkkk(1));
                    printf(" *** LTFB RE truncated1 *** ")
                    ltlo=ltlo(1:kkkk(1));
                  end
                  if (length(kkk)<length(ltlo))
    % figure;subplot(211);plot(ltlo);legend(' LTLO ');subplot(212);plot((indice1+correction1/3)(k(1:kkk(end))));legend(' LTRE ')
                    printf(" *** LTFB RE truncated2 %d *** ",length(ltlo)-length(kkk))
                    kltlo=kltlo(1:kkk(end));
                    ltlo=ltlo(1:kkk(end));
                  end
                  powltfb(p)=median(abs(xval1));
                  ltre=indice1(kltlo)+correction1(kltlo)/(2*N+1);
                  ltre=ltre/fs*1e9;
                  if (exist('indice1sic'))
                    ltresic=(indice1sic(kltlo)+correction1(kltlo))/(2*N+1);
                    ltresic=ltresic/fs*1e9;
                  end
                  lltre(p)=length(ltre);
                  snrlt(p)=median(10*log10(abs(SNR1r(kltlo)+SNR1i(kltlo))*fs));
                  printf("OPLO%d OPRE%d LTLO%d LTRE%d diff=%f s index-filename=%f s\t",loplo(p),lopre(p),lltlo(p),lltre(p),(kltlo(1)-koplo(1))/25,(((kltlo(1)-koplo(1))/25)-(fractionop-fractionlt)));
difftime(p)=(kltlo(1)-koplo(1))/25;
if abs((((kltlo(1)-koplo(1))/25)-(fractionop-fractionlt)))>1
  if ((loplo(p)>7400) && (lltlo(p)>7400))   % avoid truncated files
    printf(" SYNCHRO ERROR %f vs %f-%f\n",(kltlo(1)-koplo(1))/25,fractionop,fractionlt);
  end
end
                  if (length(oplo)>length(ltlo))
                    printf("len(oplo) > len(ltlo) %d\n",length(oplo)-length(ltlo))
                    oplo=oplo(1:length(ltlo));
                    opre=opre(1:length(ltlo));
                    if (exist('opresic'))
                      opresic=opresic(1:length(ltlo));
                    end
                  else
                    if (length(ltlo)>length(oplo))
                      printf("len(ltlo) > len(oplo) %d\n",length(ltlo)-length(oplo))
                      ltlo=ltlo(1:length(oplo));
                      ltre=ltre(1:length(oplo));
                      if (exist('ltresic'))
                        ltresic=ltresic(1:length(oplo));
                      end
                    end
                  end
                  if ((length(opre)>2) && (length(ltre)>2))
                    [~,opre2]=polyfit([1:length(opre)],opre,2);
                    [~,ltre2]=polyfit([1:length(opre)],ltre,2);
                    res2=0.5*((opre2.yf-oplo)-(ltre2.yf-ltlo));
                    k=find(abs(res2-median(res2))>5);  % remove outliers
                    if (isempty(k)==0)
                       printf(" removed %d TWSTFT outliers",length(k));
                    end
                    res2(k)=NaN;
                    if (exist('opresic'))
                      [~,opre2sic]=polyfit([1:length(opre)],opresic,2);
                      [~,ltre2sic]=polyfit([1:length(opre)],ltresic,2);
                      res2sic=0.5*((opre2sic.yf-oplo)-(ltre2sic.yf-ltlo));
                      k=find(abs(res2sic-median(res2sic))>5);  % remove outliers
                      res2sic(k)=NaN;
                    end
                    % res2=mod(res2,200/(2*N+1)/2);
                  end
                
                  res=0.5*((opre-oplo)-(ltre-ltlo));
                  k=find(abs(res-median(res))>5);  % remove outliers
                  res(k)=NaN;
                  if (exist('opresic'))
                    ressic=0.5*((opresic-oplo)-(ltresic-ltlo));
                    ressic(k)=NaN;
                  end
                  if std(res)>3 
                    ll
        %            figure
        %            subplot(221)
        %            plot([0:length(res)-1]/25,res);xlabel(' time (s) ');ylabel(' TWSTFT (ns) ');title(strrep(nom,' _',' '))
        %            subplot(222);plot(ltlo);hold on;plot(oplo)
        %            subplot(223);plot(ltre);
        %            subplot(224);plot(opre);
                  end
            % eval([' print - dpdfcrop ',dl(ll).name,'.pdf '])
            % pause
            % close all
                  % res=mod(res,200/(2*N+1)/2);
                  ki=find(res>median(res)+10); res(ki)=res(ki)-200/(2*N+1)/2;
                  ki=find(res<median(res)-10); res(ki)=res(ki)+200/(2*N+1)/2;
                  if (exist('ressic'))
                    ki=find(ressic>median(ressic)+10); ressic(ki)=ressic(ki)-200/(2*N+1)/2; % /2 for TW analysis
                    ki=find(ressic<median(ressic)-10); ressic(ki)=ressic(ki)+200/(2*N+1)/2; 
                  end
                  if (1==0)
                     if mean(res)<-10
                        res=res+200/(2*N+1)/2;
                     end
                     if mean(res)>20
                        res=res-200/(2*N+1)/2;
                     end
                     if mean(res2)<-10
                        res2=res2+200/(2*N+1)/2;
                     end
                     if mean(res)>20
                        res2=res2-200/(2*N+1)/2;
                     end
                  end
                  if (affiche==1)
                      %   figure
                      %   subplot(313);
                      %   plot([0:length(res)-1]/25,res-res(1))
                      %   xlabel(' time (s) ')
                      %   ylabel(' TW delay (ns) ')
                      %   hold on
                  end
                  resmean(p)=mean(res);
printf("LO: %f %f\n",mean(oplo),mean(ltlo));
% line([length(res) length(res)+10],[resmean(p) resmean(p)])

                  if (exist('ressic'))
                    resmeansic(p)=mean(ressic);
                  end
                  ng=find(abs(res-resmean(p))>5); % any value larger than 5 ns
                  if (isempty(ng)==0)
                     printf("PROBLEM NG SAMPLES: %d\n");
                  end
                  resstd(p)=std(res);
                  resmean2(p)=mean(res2);
                  resstd2(p)=std(res2);
                  if (exist('ressic'))
                    resstdsic(p)=std(ressic);
                    resmean2sic(p)=mean(res2sic);
                    resstd2sic(p)=std(res2sic);
                  end
                  if (std(res)>20)
                    if (affiche==1)
                       subplot(321);plot((oplo-oplo(1)));
                       hold on;plot(ltlo-ltlo(1));legend('OP','LTFB','location','southeast');ylabel('delay (ns)')
                       subplot(322);plot(ltre-ltre(1));legend('LTFB','location','southeast');ylabel('delay (ns)')
                       subplot(323);plot(opre-opre(1));legend('OP','location','southeast');ylabel('delay (ns)')
                       subplot(324);plot(abs(xval1));ylabel('|xval1|');line([k(1) k(1)],[0 max(abs(xval1))]);line([k(end) k(end)],[0 max(abs(xval1))])
                    end
                  end
                  if (gen_1s==1)
                     fo=fopen([num2str(ladate(p)),'.1s'],'w');
                     fprintf(fo,"# MJD\t\tOPlocal\tOPremote\tLTFBlocal\tLTBBremote\n");
                     cpt=0;
                     for k=1:25:length(opre)-25  % generate 1s files
%% remove filtering on OPLO and LTLO: std is so low, the >std(oplo(k:k+25-1)*3 is meaningless
                        [aoplo,boplo]=polyfit([k-1:k+25-2]/25,oplo(k:k+25-1),1);
%                        bon=find(abs(oplo(k:k+25-1)-boplo.yf)<std(oplo(k:k+25-1)-boplo.yf)*3);
%                        if (length(bon)!=length(oplo(k:k+25-1)))
%                            printf("filtrage OPLO de %d points\n",length(oplo(k:k+25-1))-length(bon));
%                            [aoplo,boplo]=polyfit([k-1:k+25-2](bon)/25,oplo(k:k+25-1)(bon),1);
%                            soloplo=boplo.yf(floor(length(bon)/2)+1);
%                        else
                            soloplo=boplo.yf(13); % 13=[0:25]/2
%                        end
                        [aopre,bopre]=polyfit([k-1:k+25-2]/25,opre(k:k+25-1),1);
                        bon=find(abs(opre(k:k+25-1)-bopre.yf)<std(opre(k:k+25-1)-bopre.yf)*3);  % 3 sigma criterion
                        solop=bopre.yf;
                        if (length(bon)!=length(opre(k:k+25-1)))
                            if (length(opre(k:k+25-1))-length(bon))==1
                               printf("o");
                            else
                               printf("filtrage OPRE de %d points\n",length(opre(k:k+25-1))-length(bon));
                               pasbon=find(abs(opre(k:k+25-1)-bopre.yf)>std(opre(k:k+25-1)-bopre.yf)*3)
                            end
                            [aopre,bopre]=polyfit([k-1:k+25-2](bon)/25,opre(k:k+25-1)(bon),1);
                            solop=polyval(aopre,[k-1:k+25-2]);
                        end
                        solopre=solop(13); % 13=[0:25]/2
                        [altlo,bltlo]=polyfit([k-1:k+25-2]/25,ltlo(k:k+25-1),1);
%                        bon=find(abs(ltlo(k:k+25-1)-bltlo.yf)<std(ltlo(k:k+25-1)-bltlo.yf)*3);
%                        if (length(bon)!=length(ltlo(k:k+25-1)))
%                            printf("filtrage LTLO de %d points\n",length(oplo(k:k+25-1))-length(bon));
%                            [aoplo,boplo]=polyfit([k-1:k+25-2](bon)/25,ltlo(k:k+25-1)(bon),1);
%                            solltlo=bltlo.yf(floor(length(bon)/2)+1);
%                        else
                            solltlo=bltlo.yf(13); % 13=[0:25]/2
%                        end
                        [altre,bltre]=polyfit([k-1:k+25-2]/25,ltre(k:k+25-1),1);
                        bon=find(abs(ltre(k:k+25-1)-bltre.yf)<std(ltre(k:k+25-1)-bltre.yf)*3);
                        sollt=bltre.yf; % might be overwritten if cleaning outliers
                        if (length(bon)!=length(ltre(k:k+25-1)))
                            if (length(ltre(k:k+25-1))-length(bon))==1
                               printf(".");
                            else
                               printf("filtrage LTRE de %d points: ",length(ltre(k:k+25-1))-length(bon));
                               pasbon=find(abs(ltre(k:k+25-1)-bltre.yf)>std(ltre(k:k+25-1)-bltre.yf)*3)
                            end 
%if (nfig<4)
%subplot(3,1,nfig)
%plot(ltre(k:k+25-1)-bltre.yf)  % XXX
%end
                            [altre,bltre]=polyfit([k-1:k+25-2](bon)/25,ltre(k:k+25-1)(bon),1);
%if (nfig<4)
%hold on
%plot(bon,ltre(k:k+25-1)(bon)-bltre.yf)
%nfig=nfig+1;
%end
                            sollt=polyval(altre,[k-1:k+25-2]);
                        end
                        solltre=sollt(13); % 13=[0:25]/2
                        fprintf(fo,"%f\t%f\t%f\t%f\t%f\n",ladate(p)+cpt/86400,soloplo,solopre,solltlo,solltre);
                        cpt++;
                     end
                     fclose(fo);
                  end
                  res25=conv(res,ones(25,1)/25)(25:end-25);
                  res252=conv(res2,ones(25,1)/25)(25:end-25);
                  resmean25(p)=mean(res25);
                  resmean252(p)=mean(res252);
                  resstd25(p)=std(res25);
                  resstd252(p)=std(res252);
                  if (exist('ressic'))
                    res25sic=conv(ressic,ones(25,1)/25)(25:end-25);
                    res252sic=conv(res2sic,ones(25,1)/25)(25:end-25);
                    resmean25sic(p)=mean(res25sic);
                    resmean252sic(p)=mean(res252sic);
                    resstd25sic(p)=std(res25sic);
                    resstd252sic(p)=std(res252sic);
                  end
                  if (length(opre)>2)
                    opslope(:,p)=polyfit([0:length(opre)-1]/25,opre,1);
                    ltslope(:,p)=polyfit([0:length(opre)-1]/25,ltre,1);
                    if (length(res)>800)
                       [fftvalmax(p),fftmax(p)]=max(abs(fftshift(fft(res-mean(res))))(floor(length(res)/2):floor(length(res)/2)+400));
                    else
                       [fftvalmax(p),fftmax(p)]=max(abs(fftshift(fft(res-mean(res))))(floor(length(res)/2):end));
                    end
                    resf=fftshift(fft(res));
%                    resf(floor(length(res)/2)-2+fftmax(p):floor(length(res)/2)+fftmax(p))=0;
%                    res=real(ifft(fftshift(resf)));
%                    resfiltm(p)=mean(res);
%                    resfilts(p)=std(res);
%                    res25=conv(res,ones(25,1)/25)(25:end-25);
%                    resfmean25(p)=mean(res25);
%                    resfstd25(p)=std(res25);
                  end
                else  % if length(nomre)>0
                  resmean(p)=NaN;
                  resstd(p)=NaN;
                  resmean25(p)=NaN;
                  resstd25(p)=NaN;
                  fftmax(p)=NaN;
                  loplo(p)=NaN;
                  lltlo(p)=NaN;
                  ltslope(:,p)=NaN;
                  opslope(:,p)=NaN;
                  ladate(:,p)=NaN;
                  difftime(p)=NaN;
                end
              end % if (isempty(nom))  
            end
          end
end  % if name != localhost, i.e. if first letter is 'r'
        else
          resmean(p)=NaN;
          resstd(p)=NaN;
          resmean25(p)=NaN;
          resstd25(p)=NaN;
          fftmax(p)=NaN;
          loplo(p)=NaN;
          lltlo(p)=NaN;
          ltslope(:,p)=NaN;
          opslope(:,p)=NaN;
          ladate(:,p)=NaN;
          difftime(p)=NaN;
        end  % if length(oplo)>2
      else
        printf("\nexist OP remote failed %s\n",nom);
      end % exist
    end   % exist xval1
  end
  p=p+1;
  if (ll<length(dl)-1)
    clear oplo opre xval1 ltlo ltre
  end
end
%k=find(resstd25>5);  % 1.65 ns
%resmean(k)=NaN;resstd(k)=NaN;resmean25(k)=NaN;resstd25(k)=NaN;ltslope(:,k)=NaN;opslope(:,k)=NaN;fftmax(k)=NaN;snrop(k)=NaN;snrlt(k)=NaN;
%k=find(abs(resmean>20));      % outliers
%resmean(k)=NaN;resstd(k)=NaN;resmean25(k)=NaN;resstd25(k)=NaN;ltslope(:,k)=NaN;opslope(:,k)=NaN;fftmax(k)=NaN;snrop(k)=NaN;snrlt(k)=NaN;
 
k=find(resstd25==0);  % 1.65 ns
resmean(k)=NaN;
resstd(k)=NaN;
resmean25(k)=NaN;
resmean252(k)=NaN;
resstd25(k)=NaN;
ltslope(:,k)=NaN;
opslope(:,k)=NaN;
fftmax(k)=NaN;
snrop(k)=NaN;
snrlt(k)=NaN;
ladate(k)=NaN;
 
k=find(abs(resmean==0));      % outliers
resmean(k)=NaN;
resstd(k)=NaN;
resmean25(k)=NaN;
resmean252(k)=NaN;
resstd25(k)=NaN;
ltslope(:,k)=NaN;
opslope(:,k)=NaN;
fftmax(k)=NaN;
snrop(k)=NaN;
snrlt(k)=NaN;
ladate(k)=NaN;

k=find(resmean25>1000);resmean25(k)=resmean25(k)-2e7;
rr=(mod(resmean25,50));
k=find(rr<10);rr(k)=rr(k)+50;
plot(rr)

return

 
figure(1)
hold on
subplot(211)
s=mod(resmean25,200/(2*N+1)/2);
k=find(s>10);s(k)=s(k)-200/(2*N+1)/2;
k=find(s<-22);s(k)=s(k)+200/(2*N+1)/2;
k=find(s>0);s(k)=s(k)-200/(2*N+1)/2;
resmean25=s';
errorbar (ladate-60000, s, resstd25)
hold on
plot(ladate-60000, s, 'ro') %
xlim([1117 max(ladate - 60000)]);
%ylim ([-1 10]);
xlabel('MJD (day)');
ylabel('TWSTFT delay (ns) @ 1 s'); 
kzero=find(difftime==0);
plot(ladate(kzero)-60000,s(kzero),'go');

subplot(212)
s=mod(resmean25sic,200/(2*N+1)/2);
k=find(s>10);s(k)=s(k)-200/(2*N+1)/2;
k=find(s<-22);s(k)=s(k)+200/(2*N+1)/2;
k=find(s>0);s(k)=s(k)-200/(2*N+1)/2;
resmean25sic=s';
errorbar (ladate-60000, s, resstd25sic)
hold on
plot(ladate-60000, s, 'ro') %
xlim([1117 max(ladate - 60000)]);
%ylim ([-1 10]);
xlabel('MJD (day)');
ylabel('TWSTFT delay SIC (ns) @ 1 s'); 

figure; hold on;subplot (211)
s=mod(resmean252,200/(2*N+1)/2);
k=find(s>10);
s(k)=s(k)-200/(2*N+1)/2;
resmean252 = s ';
errorbar(ladate-60000,s,resstd252)
hold on
plot(ladate-60000,s,' ro ')
xlim([1117 max(ladate - 60000)]);
ylim([-20.5 -10.5]);
xlabel('MJD (day)');ylabel('TWSTFT delay (ns) polyfit')
% load d_op_ltfb.txt 
% errorbar(d_op_ltfb(:,1)-60000,d_op_ltfb(:,3)+resmean25(2),d_op_ltfb(:,4))

subplot(212)
hold on
s=mod(resmean252sic,200/(2*N+1)/2);
k=find(s>10);
s(k)=s(k)-200/(2*N+1)/2;
resmean252 = s ';
errorbar(ladate-60000,s,resstd252sic)
hold on
plot(ladate-60000,s,' ro ')
xlim([1117 max(ladate - 60000)]);
ylim([-16.5 -14.5]);
xlabel('MJD (day)');ylabel('TWSTFT delay (ns) polyfit')

ladate=ladate';
save -text ladate ladate
save -text resmean25 resmean25 
save -text resmean252 resmean252 
save -text resmean25sic resmean25sic
save -text resmean252sic resmean252sic

figure
subplot (211)
fftmax =fftmax*2.5e6/1e5./loplo;
%*coderate / codelength / filelength
plot (ladate - 60000, fftmax);
xlabel ('MJD-60000 (days)');ylabel ('FFT max position (Hz)') % ylim ([0 2]);
xlim ([1117 max(ladate - 60000)]);
subplot (212) 
plot (ladate - 60000, ltslope(1,:));
hold on
plot (ladate - 60000, opslope(1,:));
ylabel ('slope (ns/s)')
xlabel ('MJD-60000 (days)') % xlim ([829 max (ladate - 60000)]);
%ylim ([-10 10]);

figure
subplot (211)
plot (ladate - 60000, loplo(1,:));
hold on;plot (ladate - 60000, lltlo(1,:));
legend ('OP', 'LTFB', 'location', 'southeast')
ylabel ('file size (bytes)')
xlabel ('MJD-60000 (days)') 
xlim ([1117 max(ladate-60000)]);

figure
subplot (211)
k = find (snrop<44);
snrop (k) = NaN;
k = find (snrlt<44);
snrlt (k) = NaN;
plot (ladate-60000, snrop);
hold on;plot (ladate-60000, snrlt);
legend ('LTFB @ OP', 'OP @ LTFB', 'location', 'southwest')
ylabel ('C/N0 (dB.Hz)')
xlabel ('MJD-60000 (days)') 
xlim ([1117 max(ladate-60000)]);

figure
subplot(211)
hold on;plot (ladate-60000, 10*log10(powop));
ylabel('LTFB power @ OP (dB)')
subplot(212)
hold on;plot (ladate-60000, 10*log10(powltfb));
ylabel('OP power @ LTFB (dB)')
xlabel ('MJD-60000 (days)') 
