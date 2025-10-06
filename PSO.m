
%% IMPLEMENTATION OF UNIFIED PSO (UPSO) %%
 %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
 
 function [xopt,fxopt, FOPT]= PSO(MaxIt,SS,dim,lb,ub,varargin)

 rand('state',sum(100*clock)); % Different random generator seeds per execution
 
 Acc = 1e-3; % Desired accuracy
fevalcount=0;
 RunStats = [ ]; % Matrix of average statistics
 
 c1 = 2; % Cognitive parameter
 c2 = 2; % Social parameter
 NR = 1; % Vecinity ratio(NR < SS should hold)

Xmax = repmat(ub, SS,1)'; 
Xmin=repmat(lb, SS,1)'; % Initial 
 
 vmax = 0.5*(Xmax-Xmin); % Maximum veolcity
 
 xopt=zeros(dim, 1);
 FOPT=zeros(MaxIt, 1);

 
    %Call psocreacioninicial function to get initial solutions
    swarm=Xmin+(Xmax-Xmin).*(rand(dim,SS));

     vel = (2*rand(dim, SS)).*(Xmax/2)-(Xmax/2); %Velocity of initial population
     bestpos = swarm; % Initial best position

% Thi part of the code calculates the costs, considering static penalty
% which can be used by default (uncomment relevant commands and comment
% the commands below the uncommendted commands)

for ii=1:SS
XXX=swarm(:,ii)';
fswarm(ii)=WeightFunction(XXX);
end
     
fbestpos=fswarm; % Inicialization costs of best position
     
% UPDATE BEST PARTICLE INDEXES
[fxopt, g_over] = min(fbestpos);
xopt(:,1) = bestpos(:,g_over);
     
FOPT(1,1)=fxopt;

%======================
% LOOP OF EVOLUTION OF THE SWARM
%======================
for iter=2:MaxIt         
    w=1-(iter/MaxIt);      
% UPDATE VELOCITIES (MOVEMENT EQUATIONS OF THE SWARM)
for i=1:SS

    % Global component PSO 
      R1 = rand(dim,1);
      R2 = rand(dim,1);
       
      G =  (w*vel(:,i) + c1.*R1.*(bestpos(:,i)-swarm(:,i)) + c2.*R2.*(bestpos(:,g_over)-swarm(:,i)));

      % Update velocity of standard UPSO 
      vel(:,i) = G; 
end
         % VELOCITY CONSTRAINT
         for i=1:dim
             for j=1:SS
                 if vel(i,j)>vmax(i,j)
                     vel(i,j)=vmax(i,j);
                 elseif vel(i, j)< -vmax(i, j);
                     vel(i,j)=-vmax(i,j);
                 end
             end
         end
         
         % UPDATE SWARM
         swarm = swarm + vel;
         
         % SWARM CONSTRAINT
        
        for i=1:SS
             for j=1:dim
                 if swarm(j,i)>Xmax(j,i)
                     swarm(j,i) = Xmax(j,i);
                 end
                 if swarm(j,i)<Xmin(j,i)
                     swarm(j,i) = Xmin(j,i);
                 end
             
             end
         end

   for ii=1:SS
XXX=swarm(:,ii)';
fswarm(ii)=WeightFunction(XXX);
fevalcount=fevalcount+1; 
end

%UPDATE BEST POSITIONS
bestpos(:,fswarm<fbestpos) = swarm(:,fswarm<fbestpos);
fbestpos(fswarm<fbestpos) = fswarm(fswarm<fbestpos);
        
         
% UPDATE SWARM INDEXES(GENERAL)
[fxopt, g_over] = min(fbestpos);
xopt(:,1) = bestpos(:,g_over); 
         
% STORE AND PLOT OPTIMAL VALUES FOR EACH ITERATION
FOPT(iter, 1)=fxopt;
 end % End of loop of swarm evolution



