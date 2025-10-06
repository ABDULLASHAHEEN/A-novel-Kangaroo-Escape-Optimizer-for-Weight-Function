
% MShOA
%  MShOA: Mantis Shrimp Optimization Algorithm                     %
%------------------------------------------------------------------------------------------------------------

function [xopt,fxopt, FOPT]= MShOA(MaxIt,SS,dim,lb,ub,varargin)

 rand('state',sum(100*clock)); % Different random generator seeds per execution
 
 Acc = 1e-3; % Desired accuracy

 RunStats = [ ]; % Matrix of average statistics
  
 xopt=zeros(dim, 1);
 FOPT=zeros(MaxIt, 1);

 fevalcount = 0; % Counter of objective function evaluations

% %%-------------------Controlling parameters--------------------------%%
b = 1;        % parameter
SearchAgents_no=SS;

%   initialization    =====================================================
Positions=initialization(SearchAgents_no,dim,ub,lb); 
for ii=1:SS   
    XXX=Positions(ii,:);
    fevalcount=fevalcount+1;
    Fitness(ii,1)=WeightFunction(XXX);
end

Convergence_curve=zeros(1,MaxIt);                   
[vMin, minIdx]= min(Fitness);
theBestVct= Positions(minIdx,:);
Polarization= randi([1, 3], 1, SearchAgents_no);
Vel_max=80;

%======================
% Main loop
%======================
for It=1:MaxIt
           
        for ii=1:size(Fitness,1) 
           if Polarization(ii)==1  % Strategy 1: Foraging, Eq. 12 in the paper
            r=randi(size(Fitness,1),1);
            while ii==r
                r=randi(size(Fitness,1),1);
            end
            D=-1+2.*rand;
            x(ii,:)=(theBestVct-Positions(ii,:))+D.*(Positions(r,:)-theBestVct);
           
           elseif Polarization(ii)==2  % Strategy 2: Attack Eq. 14 in the paper
            t=180+(360-180).*rand;
            x(ii,:)=theBestVct.*cos(t); 
            
           elseif Polarization(ii)==3 % Strategy 3: Burrow, Defense, or Shelter, Eq. 15 in the paper
            k=0+(0.3-0).*rand;
            bin=((-1).^randi(2));
            x(ii,:)=theBestVct+rand.*bin.*k.*theBestVct;
            if bin==1
                t=180+(360-180).*rand; 
                x(ii,:)=x(ii,:).*cos(t);
            end            
        end
% ::::::::::::::::::::   
    % Return the search agents that go beyond the boundaries of the search space.
        Flag4ub=x(ii,:)>ub;             
        Flag4lb=x(ii,:)<lb;
        x(ii,:)=(x(ii,:).*(~(Flag4ub+Flag4lb)))+(Flag4ub+Flag4lb).*(lb+rand(1,dim).*(ub-lb));
     end
% ::::::::::::::::::::
    Polarization= getPolarization( Positions,Fitness,x,SearchAgents_no);
    Positions=x;
    %Calculate the fitness value from the new population
    for ii=1:size(Positions,1)
           XXX=Positions(ii,:);
           fevalcount=fevalcount+1;
           Fit(ii,1)=WeightFunction(XXX); 
    end
    [VMin ,MinIdx]= min(Fit);    
    % Update the fitness and the best solution found
    if VMin<vMin 
        theBestVct= Positions(MinIdx,:);
        vMin=VMin;
    end
    Fitness=Fit;
    
% UPDATE Generation INDEXES(GENERAL)
xopt(:,1)=theBestVct';
fxopt=vMin;
FOPT(It,1)=fxopt;  
end % End of loop 


function Positions=initialization(SearchAgents_no,dim,ub,lb)
Boundary_no= size(ub,2); % numnber of boundaries, 
% If the boundaries of all variables are equal and user enter a signle
% number for both ub and lb
if Boundary_no==1
    Positions=rand(SearchAgents_no,dim).*(ub-lb)+lb; 
end
% If each variable has a different lb and ub
if Boundary_no>1
    pos_1=ub-lb;
    pos_2=ones(SearchAgents_no,1);
    pos_3=pos_2*pos_1;
    Positions=rand(SearchAgents_no,dim).*pos_3+lb;
end

function Polarization=getPolarization(Positions,Fitness,x,SearchAgents_no)
fi=10; a=45-fi; b=45+fi; c=135-fi; d=135+fi;
k1=randi(SearchAgents_no);
k2=k1+randi(SearchAgents_no-1);
Positions=circshift(Positions,k1,1); 
x=circshift(x,k2,1);
  
for i=1:size(Fitness,1)
    v1=Positions(i,:)/norm(Positions(i,:));
    v2=x(i,:)/norm(x(i,:));
    angulo=rad2deg(acos(dot(v1,v2)));
    if angulo>90               
        LinH=180-angulo;
        LinV=angulo-90;
        if angulo<=135
            PolC=135-angulo;
        else
            PolC=angulo-135;
        end
        if (angulo<=d && angulo>=c)
        PolC=0;
        end
    else
        LinH=angulo-0;
        LinV=90-angulo;
        if angulo<=45
            PolC=45-angulo;
        else
            PolC=angulo-45;
        end
        if (angulo<=b && angulo>=a)
            PolC=0;
        end
    end                       
    angulo1(i)=angulo;
    ref=[LinH LinV PolC];
    [dif_1(i,1), Idx_Ang1(i,1)]=min(ref);
end

for i=1:size(Fitness,1)
    angulo=randi([1, 90]);
    if angulo>90
        LinH=180-angulo;
        LinV=angulo-90;
        if angulo<=135
            PolC=135-angulo;
        else
            PolC=angulo-135;
        end
        if (angulo<=d && angulo>=c)
        PolC=0;
        end
    else
        LinH=angulo-0;
        LinV=90-angulo;
        if angulo<=45
            PolC=45-angulo;
        else
            PolC=angulo-45;
        end
        if (angulo<=b && angulo>=a)
            PolC=0;
        end
    end
    angulo2(i)=angulo;
    ref=[LinH LinV PolC];
    [dif_2(i,1), Idx_Ang2(i,1)]=min(ref);
end

for  i=1:size(Fitness,1)
    eyes=min(dif_1(i),dif_2(i)); 
    if eyes==dif_1(i)
        lightPol=Idx_Ang1(i);
    elseif eyes==dif_2(i)
        lightPol=Idx_Ang2(i);
    else
        disp('Polarization Error!')
    end
    Polarization(1,i)=lightPol;    
end
   
