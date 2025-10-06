% Weight minimiation function definition
function f = WeightFunction(x)
    %% Weight Minimization of a Speed Reducer
    fitx = 0.7854*x(:,1).*x(:,2).^2.*(3.3333.*x(:,3).^2+14.9334.*x(:,3)-43.0934)-1.508.*x(:,1).*(x(:,6).^2+x(:,7).^2).....
        +7.477.*(x(:,6).^3+x(:,7).^3)+0.7854.*(x(:,4).*x(:,6).^2+x(:,5).*x(:,7).^2);
  
    g(:,1) = -x(:,1).*x(:,2).^2.*x(:,3)+27;
    g(:,2) = -x(:,1).*x(:,2).^2.*x(:,3).^2+397.5;
    g(:,3) = -x(:,2).*x(:,6).^4.*x(:,3).*x(:,4).^(-3)+1.93;
    g(:,4) = -x(:,2).*x(:,7).^4.*x(:,3)./x(:,5).^3+1.93;
    g(:,5) = 10.*x(:,6).^(-3).*sqrt(16.91.*10^6+(745.*x(:,4)./(x(:,2).*x(:,3))).^2)-1100;
    g(:,6) = 10.*x(:,7).^(-3).*sqrt(157.5.*10^6+(745.*x(:,5)./(x(:,2).*x(:,3))).^2)-850;
    g(:,7) = x(:,2).*x(:,3)-40;
    g(:,8) = -x(:,1)./x(:,2)+5;
    g(:,9) = x(:,1)./x(:,2)-12;
    g(:,10) = 1.5.*x(:,6)-x(:,4)+1.9;
    g(:,11) = 1.1.*x(:,7)-x(:,5)+1.9;
    h = 0;
    No_gconstraints=length(g);
    No_hconstraints=0;
    Par.DELTAinq=zeros(11,1)';
    Par.DELTA=[];
    vio_det = violation_2(g,h,Par.DELTAinq, No_gconstraints, No_hconstraints, Par.DELTA,2 );
    viol1=sum(vio_det,2)/(No_gconstraints+No_hconstraints);
    f=fitx+10^20*viol1;
end  
