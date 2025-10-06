
%% Water Uptake and Transport in Plants (WUTP) Algorithm

% Citation details:
% Braik, M., Al-Hiary, H. A novel meta-heuristic optimization algorithm inspired by water uptake and transport in plants. 
% Neural Comput & Applic (2025). 
% https://doi.org/10.1007/s00521-025-11228-z
                   %
%------------------------------------------------------------------------------------------------------------

function [xopt,fxopt,fevalcount, FOPT, RunStats]= WUTP(MaxIt,SS,dim,lb,ub,varargin)

 rand('state',sum(100*clock)); % Different random generator seeds per execution
 
 Acc = 1e-3; % Desired accuracy

 RunStats = [ ]; % Matrix of average statistics
 
 xopt=zeros(dim, 1);
 FOPT=zeros(MaxIt, 1);
     
% %%-------------------Controlling parameters--------------------------%%
no_particles=SS;
fevalcount=0;
%   initialization    =====================================================
y=initialization(no_particles,dim,ub,lb);
% Generation of initial velocity
J=0.1*y; % initial velocity
%% Evaluate the initial fitness (fitness of the initial population)
cost = zeros (no_particles,1);
for ii=1:SS   
    XXX=y(ii,:);
    fevalcount=fevalcount+1;
    cost(ii,1)=WeightFunction(XXX);
end

%% Initalize the parameters of WUTP
fitness=cost; % Initial fitness of the random positions of WUTP
 
[fmin0,index]=min(cost);
yo=y;
pbest = y; % Best position initialization
gbest = y(index,:); % initial global position

p=0.5; % Alternate parameter
rho=1000;   % WaterDensity
eta=0.0018;
g=9.81;  % Gravitational force
Lp=1.0*10^-9; %  Radial hydraulic conductivity
D=1*10^-9; % Diffusivity coefficient
K=1*10^-9; % Hydraulic conductivity
a=1;

%======================
% Main loop
%======================
for It=1:MaxIt
           
        lambda=1.0 - rand/2;
nu =  (1*10^-7)/(1 + exp((It-MaxIt/2)/100));
 
rr=0.1;

%% Water in Motion: Drivers of Flow
 
sigma = 1; %can be rand;
for i=1:size(y,1)
          rand_index = ceil(no_particles*rand());
           pbeta = pbest(rand_index, :);
           c1 = rand;
           c2 = rand;
            J(i,:)= lambda*J(i,:) + c1*Lp *(y(i,:) - sigma* pbeta) + c2*rho *g*(y(i,:) - yo(i,:)) ; %
end
  
 
%% Flow of Water Through Soil- Horizontal (Darcy's and Fick's Law (water movement from soil to roots))
     % Flow of water in porous medium through soil 

  for i=1:size(y,1)    % Horizontal flow of water (Darcy's Law)
  for j= 1:dim           
            c3=rand();
            c4=rand();
            c5=rand();
             if c3 < p  % large pores  - Henry Darcy  
                     if c4 > 0.1
                         y(i,j)=  y(i,j) - J(i,j)./K;
                     else
                        y(i,j)= y(i,j) - nu* (lb(j) - ((lb(j) - ub(j))*rand));
                     end
                     
              else %Horizontal flow of water (Fick's equation)
               if c5 > 0.1 % Fick
                    y(i,j)=  y(i,j) - J(i,j)./(2*D*pi*a^2); 
             else
                   y(i,j)=  y(i,j) - nu* (lb(j) - ((lb(j) - ub(j))*rand)); 
            end

             end
         end
  end
  
%% Flow of Water Through Soil- Vertical Flow (Darcy's and Fick's Law (water movement from soil to roots))
    
  for i=1:size(y,1)    % Horizontal flow of water (Darcy's Law)
    for j= 1:dim           
            
             if rand() > p  % large pores  - Darcy (Richard Law)
                     if rand() > 0.1
                         y(i,j)=  y(i,j) - J(i,j)./(K) + K*rho *g*(y(i,j) - yo(i,j)) *rand;  
                     else
                       y(i,j)= y(i,j) - nu* (lb(j) - ((lb(j) - ub(j))*rand));  
                     end
                     
            else %Vertical flow of water (Fick's equation) 
                  if rand() > 0.1 % Fick
                        y(i,j)=  y(i,j) - J(i,j)./(2*D*pi*a^2) + D*rho *g*(y(i,j) - yo(i,j)) *rand;  
                  else
                       y(i,j)= y(i,j) - nu* (lb(j) - ((lb(j) - ub(j))*rand)); 
                  end
            end
      end
  end

%% Water Movement from Soil to Root Surface
 % Richards' equation and Darcy's Law
 % Uptake of water by roots

 for j= 1:dim           
    for i=1:size(y,1)    %  Darcy's Law 
           rand_index = ceil(no_particles*rand());
           pbeta = pbest(rand_index, :); 
             if rand() > p  % large pores  - Darcy's Law 
                
                 y(i,j)=  y(i,j) - J(i,j)./(K) + K*rho *g*(y(i,j) - yo(i,j)) *rand;
 
             else %Vertical flow of water - Richards' Law 
                 y(i,j) = y(i,j) - J(i,j)./(K*pi*a^2)  +  rand*(pbeta(j)- yo(i,j)) ;

             end
         end
 end

%% Movement of Water from Root Surface to Xylem
 chi = 0.5;
   for j= 1:dim           
     for i=1:size(y,1)     
           rand_index = ceil(no_particles*rand());  
           pbeta = pbest(rand_index, :); 
             if rand() < 0.1  
                 
                y(i,j)= y(i,j) - nu*(lb(j) - ((lb(j) - ub(j))*rand));
             else   
               
                y(i,j) = y(i,j) - J(i,j)./(Lp) - 1 *chi*(y (i,j) - yo(i,j))*rand  + 1*1 *1*(pbeta(j) - y(i,j)) *rand;  
       
             end
         end
   end
%% Water Movement through Xylem to the Leaves 
    %  Poiseuille's Law   
 
   for i=1:size(y,1)
       if rand<rr
           for j=1:dim
                 y(i,j)= y(i,j) - nu* (lb(j) - ((lb(j) - ub(j))*rand));
           end 
         else
             y(i,:)=y(i,:) + 1*J(i,:)*(8*eta/pi*a^4);
   
        end
   end

%% Handling boundary violations
for i=1:size(y,1)
    for j=1:dim
        if y(i,j)<lb(j)
            y(i,j)=lb(j);
        elseif y(i,j)>ub(j)
            y(i,j)=ub(j);
        end
    end
end
%  
%% Update global, best and new positions
    for ii=1:no_particles 
        
            XXX=y(ii,:);
    fevalcount=fevalcount+1;
    cost(ii)=WeightFunction(XXX);
        
        if lb - y(ii,:)<= 0 & ub - y(ii,:)>=0
            
             yo(ii,:)=y(ii,:);          % Update position
         
             if cost(ii)<fitness(ii)
                 pbest(ii,:) = y(ii,:); % Update the best positions
                 fitness(ii)=cost(ii);   % Update the fitness
            end
            
         end
    end

%% Finding out the best positions
[fmin,index]=min(fitness);  

% Updating gbest and best fitness

if fmin < fmin0
    gbest = pbest(index,:); % Update the global best positions
    fmin0 = fmin;
end

%% Obtain the results
%   outmsg = ['Iteration# ', num2str(t) , '  fitness= ' , num2str(fmin0)];
%   disp(outmsg);

%{
 if t>2
     set(0, 'CurrentFigure', f1)

        line([t-1 t], [ccurve(t-1) ccurve(t)],'Color','b'); 
        title({'Convergence curve'},'interpreter','latex','FontName','Times','fontsize',12);
        xlabel('Iteration');
        ylabel('Best score obtained so far');
        drawnow 
 end 
   %}
    
% UPDATE Generation INDEXES(GENERAL)
xopt(:,1)=gbest';
fxopt=fmin0;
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

   
