
% RIME
 function [xopt,fxopt, FOPT]= RIME(MaxIt,SS,dim,Lb,Ub,varargin)

 rand('state',sum(100*clock)); % Different random generator seeds per execution
 
 Acc = 1e-3; % Desired accuracy

 RunStats = [ ]; % Matrix of average statistics
  
 xopt=zeros(dim, 1);
 FOPT=zeros(MaxIt, 1);

% initialize position
Best_rime=zeros(1,dim);
Best_rime_rate=inf;%change this to -inf for maximization problems
N=SS;
Rime_rates=zeros(1,N);%Initialize the fitness value
newRime_rates=zeros(1,N);
W = 5;%Soft-rime parameters, discussed in subsection 4.3.1 of the paper

%   initialization    =====================================================
for ii=1:SS
    Rimepop(ii,:)=rand(1,dim).*(Ub-Lb)+Lb;
    XXX=Rimepop(ii,:);
    Rime_rates(1,ii)=WeightFunction(XXX);
        if Rime_rates(1,ii)<Best_rime_rate
        Best_rime_rate=Rime_rates(1,ii);
        Best_rime=Rimepop(ii,:);
    end
end

%=========
 % LOOP 
%=========
for iter=1:MaxIt
    RimeFactor = (rand-0.5)*2*cos((pi*iter/(MaxIt/10)))*(1-round(iter*W/MaxIt)/W);%Parameters of Eq.(3),(4),(5)
    EN =sqrt(iter/MaxIt);%Eq.(6)
    newRimepop = Rimepop;%Recording new populations
    normalized_rime_rates=normr(Rime_rates);%Parameters of Eq.(7)
    for i=1:SS
        for j=1:dim
            %Soft-rime search strategy
            r1=rand();
            if r1< EN
                newRimepop(i,j)=Best_rime(1,j)+RimeFactor*((Ub(j)-Lb(j))*rand+Lb(j));%Eq.(3)
            end
            %Hard-rime puncture mechanism
            r2=rand();
            if r2<normalized_rime_rates(i)
                newRimepop(i,j)=Best_rime(1,j);%Eq.(7)
            end
        end
    end
    for ii=1:SS
        %Boundary absorption
        Flag4ub=newRimepop(ii,:)>Ub;
        Flag4lb=newRimepop(ii,:)<Lb;
        newRimepop(ii,:)=(newRimepop(ii,:).*(~(Flag4ub+Flag4lb)))+Ub.*Flag4ub+Lb.*Flag4lb;
        XXX=newRimepop(ii,:);
        newRime_rates(1,ii)=WeightFunction(XXX);
        %Positive greedy selection mechanism
        if newRime_rates(1,ii)<Rime_rates(1,ii)
            Rime_rates(1,ii) = newRime_rates(1,ii);
            Rimepop(ii,:) = newRimepop(ii,:);
            if newRime_rates(1,ii)< Best_rime_rate
               Best_rime_rate=Rime_rates(1,ii);
               Best_rime=Rimepop(ii,:);
            end
        end
    end
    
% UPDATE Generation INDEXES(GENERAL)
xopt(:,1)=Best_rime';
fxopt=Best_rime_rate;
FOPT(iter,1)=fxopt; 

 end % End of loop 


 