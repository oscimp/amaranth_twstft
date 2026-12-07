clear -x debut*

dl=dir('SP/code4_0_0*gz');
for m=1:length (dl)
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
printname=1;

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
for ll=debut:length(dl)
%% SP loopback
dl(ll).name
  if (printname==1)
    printf("SP/%s ",dl(ll).name); % strrep(dl(ll).name,'localclaudio',''));
  end
  clear xval1 indice1 correction1 fs
  eval(['load SP/',dl(ll).name]);
  if (exist('fs')==0) fs=5e6;N=1; else N=0;end
  fsrem(p)=fs;
  if (dl(ll).name(1)=='l')
    fractionsp=str2num(dl(ll).name(24:40)); 
  else
    fractionsp=str2num(dl(ll).name(22:38)); 
  end
  if exist('xval1')   % detect beginning and end of recording on loopback
    ksplo=find(abs(xval1)>max(abs(xval1))/2);
    kk=find(diff(ksplo)>1);
    if (isempty(kk)==0)
       ksplo=ksplo(Nremove:kk(1));
    else
       ksplo=ksplo(Nremove:end-1); % 25 ms/code => remove first 275 ms
    end
    splo=indice1(ksplo)+correction1(ksplo)/(2*N+1);
    splo=splo/fs*1e9;
    lsplo(p)=length(splo);
    xval1splo=xval1(ksplo);
  
    % sample loss at SP loopback
    kk=find(abs(diff(splo))>2);  % 2 ns jump in loopback !
    if (isempty(kk)==0)
       if (kk(1)>1)
          kk=kk(1);
          printf("Sample loss at %d ",kk);
          if (kk>1)
            splo=splo(1:kk-1);
          end
       end
    end
    if (length(splo)>102)
      if (dl(ll).name(1)=='l')
         nom=strrep(strrep(dl(ll).name,'local','remote'),'_2','_1');
     else
         nom=strrep(strrep(dl(ll).name,'code4_0_0','code1_1_0'),'_2','_1');
     end
     nomsptmp=dir(['SP/',nom(1:19),'*']);
     if (isempty(nomsptmp)==0)
       nomsptmp=nomsptmp(1).name;
     else
       nomsptmp="absent";
     end
%% SP remote
      if (exist(['SP/',nomsptmp])==2)
        if (printname==1)
          printf("SP/%s ",nomsptmp); % strrep(dl(ll).name,'remoteclaudio',''))
        end
        clear xval1 indice1 correction1 SNR*
%% loopback SNR
  nomsptmp
  drem=dir(['SP/',strrep(strrep(nomsptmp,'_1_0','_1_1'),'code1','code4')(1:30),'*']);
  if (isempty(drem)==0)
    eval(['load SP/',drem(1).name]);
    spsnrranging(p)=median(10*log10(abs(SNR1r(ksplo)+SNR1i(ksplo))*fs));
    clear xval1 indice1 correction1 SNR*
  else
    spsnrranging(p)=NaN;
  end
%% end loopback SNR
        eval(['load SP/',nomsptmp]);
        if (exist('xval1'))
          if (dl(ll).name(1)=='l')      % no longer with code*
            xval1=xval1(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
            indice1=indice1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
            correction1=correction1(25*10:end); % PROBLEM 260326 : local removes 10 s but not remote !
            SNR1r=SNR1r(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
            SNR1i=SNR1i(25*10:end);     % PROBLEM 260326 : local removes 10 s but not remote !
          end
          xval1=xval1(ksplo);
          powop(p)=median(abs(xval1));
          kkk=find(abs(xval1)>max(abs(xval1))/2);
          kkkk=find(diff(kkk)>1);
          if (isempty(kkkk)==0)
            printf("no useful measurement in file %d\n",ll);
            k=ksplo(1:kkkk(1));
            if kkkk(1)<length(splo)
              printf("OPlo truncated by OPre %d\n",length(splo)-kkkk(1));
              splo=splo(1:kkkk(1));
            end
          end
  
          spre=indice1(ksplo)+correction1(ksplo)/(2*N+1);
          spre=spre/fs*1e9;
          if (exist('indice1sic'))
             spresic=(indice1sic(ksplo)+correction1(ksplo))/(2*N+1);
             spresic=spresic/fs*1e9;
             spresic=spresic(1:length(splo));
          end
          lspre(p)=length(spre);
          if (length(spre)!=length(splo)) printf("OP length diff %d\n",length(spre)-length(splo));end
          spre=spre(1:length(splo));
          snrsp(p)=median(10*log10(abs(SNR1r(ksplo)+SNR1i(ksplo))*fs));
%% LTFB loopback
          nom=dir(['LTFB/code1*',dl(ll).name(12:19),'*']);  % change 260913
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
                 nomre=strrep(nom,'code1_0_0','code4_1_0');
                 nomre=dir(['LTFB/',nomre(1:19),'*']);
              end
              if length(nomre)>0
                nomre=nomre.name
%% loopback SNR
  clear xval1 indice1 correction1 SNR*
  drem=dir(['LTFB/',strrep(strrep(nomre,'_1_0','_1_1'),'code4','code1')(1:30),'*']);
  if (isempty(drem)==0)
    eval(['load LTFB/',drem(1).name]);
    ltsnrranging(p)=median(10*log10(abs(SNR1r(kltlo)+SNR1i(kltlo))*fs));
    clear xval1 indice1 correction1 SNR*
  else
    ltsnrranging(p)=NaN;
  end
  clear xval1 indice1 correction1 SNR*
%% end loopback SNR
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
                  printf("LTFBLO%d LTFBRE%d LTLO%d LTRE%d diff=%f s index-filename=%f s\t",lsplo(p),lspre(p),lltlo(p),lltre(p),(kltlo(1)-ksplo(1))/25,(((kltlo(1)-ksplo(1))/25)-(fractionsp-fractionlt)));
difftime(p)=(kltlo(1)-ksplo(1))/25;
if abs((((kltlo(1)-ksplo(1))/25)-(fractionsp-fractionlt)))>1
  if ((lsplo(p)>7400) && (lltlo(p)>7400))   % avoid truncated files
    printf(" SYNCHRO ERROR %f vs %f-%f\n",(kltlo(1)-ksplo(1))/25,fractionsp,fractionlt);
  end
end
                  if (length(splo)>length(ltlo))
                    printf("len(splo) > len(ltlo) %d\n",length(splo)-length(ltlo))
                    splo=splo(1:length(ltlo));
                    spre=spre(1:length(ltlo));
                    if (exist('spresic'))
                      spresic=spresic(1:length(ltlo));
                    end
                  else
                    if (length(ltlo)>length(splo))
                      printf("len(ltlo) > len(splo) %d\n",length(ltlo)-length(splo))
                      ltlo=ltlo(1:length(splo));
                      ltre=ltre(1:length(splo));
                      if (exist('ltresic'))
                        ltresic=ltresic(1:length(splo));
                      end
                    end
                  end
                  if ((length(spre)>2) && (length(ltre)>2))
                    [~,spre2]=polyfit([1:length(spre)],spre,2);
                    [~,ltre2]=polyfit([1:length(spre)],ltre,2);
                    res2=0.5*((spre2.yf-splo)-(ltre2.yf-ltlo));
                    k=find(abs(res2-median(res2))>5);  % remove outliers
                    if (isempty(k)==0)
                       printf(" removed %d TWSTFT outliers",length(k));
                    end
                    res2(k)=NaN;
                    if (exist('spresic'))
                      [~,spre2sic]=polyfit([1:length(spre)],spresic,2);
                      [~,ltre2sic]=polyfit([1:length(spre)],ltresic,2);
                      res2sic=0.5*((spre2sic.yf-splo)-(ltre2sic.yf-ltlo));
                      k=find(abs(res2sic-median(res2sic))>5);  % remove outliers
                      res2sic(k)=NaN;
                    end
                    % res2=mod(res2,200/(2*N+1)/2);
                  end
%figure;subplot(221);plot(spre);subplot(222);plot(splo);subplot(223);plot(ltre);subplot(224);plot(ltlo);                
                  res=0.5*((spre-splo)-(ltre-ltlo));
                  k=find(abs(res-median(res))>5);  % remove outliers
                  res(k)=NaN;
                  if (exist('spresic'))
                    ressic=0.5*((spresic-splo)-(ltresic-ltlo));
                    ressic(k)=NaN;
                  end
                  if std(res)>3 
                    ll
        %            figure
        %            subplot(221)
        %            plot([0:length(res)-1]/25,res);xlabel(' time (s) ');ylabel(' TWSTFT (ns) ');title(strrep(nom,' _',' '))
        %            subplot(222);plot(ltlo);hold on;plot(splo)
        %            subplot(223);plot(ltre);
        %            subplot(224);plot(spre);
                  end
            % eval([' print - dpdfcrlt ',dl(ll).name,'.pdf '])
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
printf("LO: %f %f\n",mean(splo),mean(ltlo));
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
                       subplot(321);plot((splo-splo(1)));
                       hold on;plot(ltlo-ltlo(1));legend('SP','LTFB','location','southeast');ylabel('delay (ns)')
                       subplot(322);plot(ltre-ltre(1));legend('LTFB','location','southeast');ylabel('delay (ns)')
                       subplot(323);plot(spre-spre(1));legend('SP','location','southeast');ylabel('delay (ns)')
                       subplot(324);plot(abs(xval1));ylabel('|xval1|');line([k(1) k(1)],[0 max(abs(xval1))]);line([k(end) k(end)],[0 max(abs(xval1))])
                    end
                  end
                  if (gen_1s==1)
                     fo=flten([num2str(ladate(p)),'.1s'],'w');
                     fprintf(fo,"# MJD\t\tSPlocal\tSPremote\tLTFBlocal\tLTFBremote\n");
                     cpt=0;
                     for k=1:25:length(spre)-25  % generate 1s files
%% remove filtering on LTFBLO and LTLO: std is so low, the >std(splo(k:k+25-1)*3 is meaningless
                        [asplo,bsplo]=polyfit([k-1:k+25-2]/25,splo(k:k+25-1),1);
%                        bon=find(abs(splo(k:k+25-1)-bsplo.yf)<std(splo(k:k+25-1)-bsplo.yf)*3);
%                        if (length(bon)!=length(splo(k:k+25-1)))
%                            printf("filtrage LTFBLO de %d points\n",length(splo(k:k+25-1))-length(bon));
%                            [asplo,bsplo]=polyfit([k-1:k+25-2](bon)/25,splo(k:k+25-1)(bon),1);
%                            solsplo=bsplo.yf(floor(length(bon)/2)+1);
%                        else
                            solsplo=bsplo.yf(13); % 13=[0:25]/2
%                        end
                        [aspre,bspre]=polyfit([k-1:k+25-2]/25,spre(k:k+25-1),1);
                        bon=find(abs(spre(k:k+25-1)-bspre.yf)<std(spre(k:k+25-1)-bspre.yf)*3);  % 3 sigma criterion
                        sollt=bspre.yf;
                        if (length(bon)!=length(spre(k:k+25-1)))
                            if (length(spre(k:k+25-1))-length(bon))==1
                               printf("o");
                            else
                               printf("filter SPRE %d samples\n",length(spre(k:k+25-1))-length(bon));
                               pasbon=find(abs(spre(k:k+25-1)-bspre.yf)>std(spre(k:k+25-1)-bspre.yf)*3)
                            end
                            [aspre,bspre]=polyfit([k-1:k+25-2](bon)/25,spre(k:k+25-1)(bon),1);
                            sollt=polyval(aspre,[k-1:k+25-2]);
                        end
                        solspre=sollt(13); % 13=[0:25]/2
                        [altlo,bltlo]=polyfit([k-1:k+25-2]/25,ltlo(k:k+25-1),1);
%                        bon=find(abs(ltlo(k:k+25-1)-bltlo.yf)<std(ltlo(k:k+25-1)-bltlo.yf)*3);
%                        if (length(bon)!=length(ltlo(k:k+25-1)))
%                            printf("filtrage LTLO de %d points\n",length(splo(k:k+25-1))-length(bon));
%                            [asplo,bsplo]=polyfit([k-1:k+25-2](bon)/25,ltlo(k:k+25-1)(bon),1);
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
                               printf("filter LTRE %d samples: ",length(ltre(k:k+25-1))-length(bon));
                               pasbon=find(abs(ltre(k:k+25-1)-bltre.yf)>std(ltre(k:k+25-1)-bltre.yf)*3)
                            end 
%if (nfig<4)
%subplot(3,1,nfig)
%plot(ltre(k:k+25-1)-bltre.yf)  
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
                        fprintf(fo,"%f\t%f\t%f\t%f\t%f\n",ladate(p)+cpt/86400,solsplo,solspre,solltlo,solltre);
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
                  if (length(spre)>2)
                    ltsllte(:,p)=polyfit([0:length(spre)-1]/25,spre,1);
                    ltsllte(:,p)=polyfit([0:length(spre)-1]/25,ltre,1);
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
                  lsplo(p)=NaN;
                  lltlo(p)=NaN;
                  ltsllte(:,p)=NaN;
                  ltsllte(:,p)=NaN;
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
          lsplo(p)=NaN;
          lltlo(p)=NaN;
          ltsllte(:,p)=NaN;
          ltsllte(:,p)=NaN;
          ladate(:,p)=NaN;
          difftime(p)=NaN;
        end  % if length(splo)>2
      else
        printf("\nexist LTFB remote failed %s\n",nom);
      end % exist
    end   % exist xval1
  end
  p=p+1;
  if (ll<length(dl)-1)
    clear splo spre xval1 ltlo ltre
  end
end
%k=find(resstd25>5);  % 1.65 ns
%resmean(k)=NaN;resstd(k)=NaN;resmean25(k)=NaN;resstd25(k)=NaN;ltsllte(:,k)=NaN;ltsllte(:,k)=NaN;fftmax(k)=NaN;snrlt(k)=NaN;snrlt(k)=NaN;
%k=find(abs(resmean>20));      % outliers
%resmean(k)=NaN;resstd(k)=NaN;resmean25(k)=NaN;resstd25(k)=NaN;ltsllte(:,k)=NaN;ltsllte(:,k)=NaN;fftmax(k)=NaN;snrlt(k)=NaN;snrlt(k)=NaN;
 
k=find(resstd25==0);  % 1.65 ns
resmean(k)=NaN;
resstd(k)=NaN;
resmean25(k)=NaN;
resmean252(k)=NaN;
resstd25(k)=NaN;
ltsllte(:,k)=NaN;
ltsllte(:,k)=NaN;
fftmax(k)=NaN;
snrlt(k)=NaN;
snrlt(k)=NaN;
ladate(k)=NaN;
 
k=find(abs(resmean==0));      % outliers
resmean(k)=NaN;
resstd(k)=NaN;
resmean25(k)=NaN;
resmean252(k)=NaN;
resstd25(k)=NaN;
ltsllte(:,k)=NaN;
ltsllte(:,k)=NaN;
fftmax(k)=NaN;
snrlt(k)=NaN;
snrlt(k)=NaN;
ladate(k)=NaN;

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
% load d_lt_ltfb.txt 
% errorbar(d_lt_ltfb(:,1)-60000,d_lt_ltfb(:,3)+resmean25(2),d_lt_ltfb(:,4))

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
fftmax =fftmax*2.5e6/1e5./lsplo;
%*coderate / codelength / filelength
plot (ladate - 60000, fftmax);
xlabel ('MJD-60000 (days)');ylabel ('FFT max position (Hz)') % ylim ([0 2]);
xlim ([1117 max(ladate - 60000)]);
subplot (212) 
plot (ladate - 60000, ltsllte(1,:));
hold on
plot (ladate - 60000, ltsllte(1,:));
ylabel ('sllte (ns/s)')
xlabel ('MJD-60000 (days)') % xlim ([829 max (ladate - 60000)]);
%ylim ([-10 10]);

figure
subplot (211)
plot (ladate - 60000, lsplo(1,:));
hold on;plot (ladate - 60000, lltlo(1,:));
legend ('LTFB', 'LTFB', 'location', 'southeast')
ylabel ('file size (bytes)')
xlabel ('MJD-60000 (days)') 
xlim ([1117 max(ladate-60000)]);

figure
subplot (211)
k = find (snrlt<44);
snrlt (k) = NaN;
k = find (snrlt<44);
snrlt (k) = NaN;
plot (ladate-60000, snrlt);
hold on;plot (ladate-60000, snrlt);
legend ('LTFB @ LTFB', 'LTFB @ LTFB', 'location', 'southwest')
ylabel ('C/N0 (dB.Hz)')
xlabel ('MJD-60000 (days)') 
xlim ([1117 max(ladate-60000)]);

figure
subplot(211)
hold on;plot (ladate-60000, 10*log10(powlt));
ylabel('LTFB power @ LTFB (dB)')
subplot(212)
hold on;plot (ladate-60000, 10*log10(powltfb));
ylabel('LTFB power @ LTFB (dB)')
xlabel ('MJD-60000 (days)') 
