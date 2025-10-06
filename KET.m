
% Sulaiman Z. Almutairi, Abdullah M. Shaheen, "A Kangaroo Escape Optimizer-Enabled 
% Fractional-Order PID Controller for Enhancing Dynamic Stability in
% Multi-area Power Systems", Fractal and Fractional, 2025

function [BestX, BestF, convergenceCurve] = KET(numKangaroos, MaxIt, dim, Low,Up)

Group_Size=round(0.05*numKangaroos);
EnergyThreshold = 0.5;
% Initialization
Kangeroo = repmat(Low, numKangaroos, 1) + rand(numKangaroos, dim) .* (repmat(Up - Low, numKangaroos, 1));
convergenceCurve = zeros(1, MaxIt);
    
KangerooFit = arrayfun(@(i) WeightFunction(Kangeroo(i,:)), 1:numKangaroos);
BestF=inf;
BestX=[];

for i=1:numKangaroos
    if KangerooFit(i)<=BestF
        BestF=KangerooFit(i);
        BestX=Kangeroo(i,:);
    end
end

convergenceCurve(1) = BestF;

% Real Behavior: In rare cases, kangaroos simulate a false movement or use herd confusion.
for It = 1:MaxIt
    
    Decoy_Drop=zeros(numKangaroos,dim);% Direction vector/matrix

    for ii=1:numKangaroos
        r=rand;
        if rand > 0.5
            % Stage 1: Escape Updating using either long jump or zigzag
            % mechanisms depending on the Energy Level
            
            % Update energy Level by means of Chaotic behaviour
            % Chaotic control variable using Logistic Map
            if It == 1
                chaotic_val = 0.7; % Initial value in (0,1)
            else
                chaotic_val = 4 * chaotic_val * (1 - chaotic_val); % Logistic Map
            end           
            Energy_Level = (1 - rand * (It / MaxIt)) * (0.95 + 0.05 * chaotic_val);   
            
            if  Energy_Level > EnergyThreshold  && rand > rand
                % Stage 1.1:  Long Jump Escape Mechanism and false move (Decoy_Drop)
                Jump=2*randn*Decoy_Drop(ii,:).*Kangeroo(ii,:);
                
                % Update the position by adding the Long Jump Escape component
                newKangeroo= Kangeroo(ii,:)+Jump;
            
            else
                % Stage 1.2: Zig-Zag Escape Mechanism (Angular perturbation)
                beta1 = 0.5;                       % Zigzag step scale
                theta_max_deg = 30;                % Max angle in degrees       
                
                % Stage 1.2: Update the position via Zig-Zag Escape Mechanism (Angular perturbation)
                newKangeroo = zigzag_escape(Kangeroo(ii,:), BestX, beta1, theta_max_deg);
                
            end
            
        else
            % Stage 2: Escape Updating by seeking for Safer_Areas
            if r<1/3
                Decoy_Drop(ii,:)=1;
            elseif r<2/3
                Decoy_Drop(ii,:)=round(rand(1,dim));
            else
                Decoy_Drop(ii,:)=round(rand(1,dim).*rand(1,dim));
            end
            
            if It<MaxIt/2 && rand>rand
                % Select the expected safe area to move by randomly selecting a position
                Safer_Area=randi(numKangaroos);
            elseif It<3*MaxIt/4
                if rand<0.75
                    % Select the expected safe area to move by selecting the best position over 
                    % a group size (random group) of a small number of kangeroos                   
                    Safe_group=randi(numKangaroos,1,Group_Size);
                    [~,Selected_one]= min(KangerooFit(Safe_group));
                    Safer_Area=Safe_group(Selected_one);
                else
                    % Select the expected safe area to move by selecting the overall best position
                    [~,Safer_Area]= min(KangerooFit);
                end
            end
            % Update the position depending on the selected Safer_Area
            % which may be a randomly picked one or the best one in a randomly picked group
            newKangeroo=Kangeroo(Safer_Area,:)+randn*Decoy_Drop(ii,:).*(Kangeroo(ii,:)-Kangeroo(Safer_Area,:));
            
        end
        % Check the permissible bound for each new Kangeroo position to be within the search space
        newKangeroo=SpaceBound(newKangeroo,Up,Low);
        
        % Evaluation: Evaluate the fitness function of the new kangeroo position
        newKangerooFit = WeightFunction(newKangeroo);   
        if newKangerooFit<KangerooFit(ii)
            KangerooFit(ii)=newKangerooFit;
            Kangeroo(ii,:)=newKangeroo;
        end
        
    end
    for ii=1:numKangaroos
        if KangerooFit(ii)<BestF
            BestF=KangerooFit(ii);
            BestX=Kangeroo(ii,:);
        end
    end
    
    % UPDATE Generation INDEXES(GENERAL)  
    % Save convergence
    convergenceCurve(It) = BestF;
    % fprintf('Iteration %d: Best Fitness = %.6f\n', It, BestF);
end

end

function  X=SpaceBound(X,Up,Low)


    Dim=length(X);
    S=(X>Up)+(X<Low);    
    X=(rand(1,Dim).*(Up-Low)+Low).*S+X.*(~S);
 
end

