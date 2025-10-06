
% Walrus Optimizer (WO) source code (Developed in MATLAB R2023a)
  
%  Muxuan Han, Zunfeng Du, Kumfai Yuen, Haitao Zhu, Yancang Li, Qiuyu Yuan. 
%  Walrus Optimizer: A novel nature-inspired metaheuristic algorithm, 
%  Expert Systems with Applications, November 2023, 122413. 
%  https://doi.org/10.1016/j.eswa.2023.122413

 function [xopt,fxopt, FOPT]= WO(MaxIt,SS,dim,lb,ub,varargin)

 rand('state',sum(100*clock)); % Different random generator seeds per execution
 
 Acc = 1e-3; % Desired accuracy

 RunStats = [ ]; % Matrix of average statistics
 
 xopt=zeros(dim, 1);
 FOPT=zeros(MaxIt, 1);

Best_Pos=zeros(1,dim); Second_Pos=zeros(1,dim);
Best_Score=inf; Second_Score=inf;%change this to -inf for maximization problems
GBestX=repmat(Best_Pos,SS,1);

Convergence_curve=zeros(1,MaxIt);
% fitness=inf(SearchAgents_no,1);

P=0.4; % Proportion of females
F_number=round(SS*P); % Number of females
M_number=F_number; % The males are equal in number to the females
C_number=SS-F_number-M_number; % Number of children
    
iter=0;% Loop counter
%% Step 1: Initialization process
%%---------------Initialization----------------------%%
 % Orbital Eccentricity (e)   
SearchAgents_no=SS;
orbital=rand(1,SearchAgents_no); %% Eq.(4)
 %% Orbital Period (T) 
T1=abs(randn(1,SearchAgents_no)); %% Eq.(5)
iter=0; %% Function evaluation counter 

for ii=1:SS   
    X(ii,:)=rand(1,dim).*(ub-lb)+lb;
end


       for iter=1:MaxIt 
           for i=1:size(X,1)
        Flag4ub=X(i,:)>ub;
        Flag4lb=X(i,:)<lb;
        X(i,:)=(X(i,:).*(~(Flag4ub+Flag4lb)))+ub.*Flag4ub+lb.*Flag4lb; % Check boundries
            XXX=X(i,:);
            fitness=WeightFunction(XXX);
        if fitness<Best_Score
            Best_Score=fitness;
            Best_Pos=X(i,:); % Update Best_pos
        end
        
        if fitness>Best_Score && fitness<Second_Score
            Second_Score=fitness;
            Second_Pos=X(i,:); % Update Second_pos
        end
    end    
           
Alpha=1-iter/MaxIt;
    Beta=1-1/(1+exp((1/2*MaxIt-iter)/MaxIt*10));
    A=2*Alpha; % A decreases linearly fron 2 to 0
    r1=rand();
    R=2*r1-1;
    Danger_signal=A*R;
    r2=rand();
    Satey_signal=r2;
    
    if abs(Danger_signal)>=1
        r3=rand();
        Rs=size(X,1);
        Migration_step=(Beta*r3^2)*(X(randperm(Rs),:)-X(randperm(Rs),:));
        X=X+Migration_step;

    elseif abs(Danger_signal)<1
        if Satey_signal>=0.5
            for i = 1:M_number
                xy=zeros(M_number,0);
                base=7;
                xy(i,1)=hal(i,base);
                M=[];
                m1=xy(i,:);
                m1=lb+m1.*(ub-lb);
                M=[M; m1];
                X(i,:)=M;
            end
            for j = M_number+1:M_number+F_number
                X(j,:) = X(j,:)+Alpha*(X(i,:)-X(j,:))+(1-Alpha)*(GBestX(j,:)-X(j,:));
            end
            for i = SearchAgents_no-C_number+1:SearchAgents_no
                P=rand;
                o=GBestX(i,:)+X(i,:).*levyFlight(dim);
                X(i,:)=P*(o-X(i,:));
            end
        end
                
        if Satey_signal<0.5 && abs(Danger_signal)>=0.5
            for i = 1:SearchAgents_no
                r4=rand;
                X(i,:)=X(i,:)*R-abs(GBestX(i,:)-X(i,:))*r4^2;
            end
        end
        
        if Satey_signal<0.5 && abs(Danger_signal)<0.5
            for i=1:size(X,1)
                for j=1:size(X,2)
                    
                    theta1=rand();
                    a1=Beta*rand()-Beta;
                    b1=tan(theta1.*pi);
                    X1=Best_Pos(j)-a1*b1*abs(Best_Pos(j)-X(i,j));
                    
                    theta2=rand();
                    a2=Beta*rand()-Beta;
                    b2=tan(theta2.*pi);
                    X2=Second_Pos(j)-a2*b2*abs(Second_Pos(j)-X(i,j));
                    
                    X(i,j)=(X1+X2)/2;
                end
            end
        end
    end

% UPDATE Generation INDEXES(GENERAL)
     fxopt=Best_Score;
     xopt(:,1) =Best_Pos';
                  
% STORE  OPTIMAL VALUES FOR EACH ITERATION
         FOPT(iter, 1)=fxopt;

 end % End of loop 

function halton=hal(index,base)
result=0;
f=1/base;
i=index;
while(i>0)
    result=result+f*mod(i,base);
    i=floor(i/base);
    f=f/base;
end
halton=result;
function [ o ]=levyFlight(d)
  
    beta=3/2;

    sigma=(gamma(1+beta)*sin(pi*beta/2)/(gamma((1+beta)/2)*beta*2^((beta-1)/2)))^(1/beta);
    u=randn(1,d)*sigma;
    v=randn(1,d);
    step=u./abs(v).^(1/beta);

    o=step;
 