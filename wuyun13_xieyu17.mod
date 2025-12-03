#Maggie_Wu_wuyun13_1010184523
#Ariel_Xie_xieyu17_1010154155
#sets
set RAW_MATERIAL; 
set PRODUCT_NUM; 
set MACHINE_NUM;
set WAREHOUSE; 

set Years;
set Months;
set Store;

#params
param product_demand{PRODUCT_NUM, Years, Months, Store}; #to store given demand from database
param average_demand {p in PRODUCT_NUM}:= 2 * (sum{y in Years, m in Months, s in Store: m =2} product_demand[p,y,m,s]/7); #demand we estimate


param rm_cost{RAW_MATERIAL};#cost of raw materials
param product_price{PRODUCT_NUM}; #how much each shoe sells for
param warehouse_op_cost{WAREHOUSE}; #cost to operate each warehouse
param rm_quantity{PRODUCT_NUM,RAW_MATERIAL} default 0; #how many of each raw material needed for a specific shoe?!
param warehouse_capacity{WAREHOUSE}; #how many shoes each warehouse can store
param rm_capacity{RAW_MATERIAL}; #how much of each raw material we have
param  machine_op_cost_per_min{m in MACHINE_NUM};#how much it costs to operate a machine per min
param average_duration{p in PRODUCT_NUM, m in MACHINE_NUM} default 0; #it takes this long to produce a product on this machine

# Decision variables
var used_this_warehouse_question_mark{WAREHOUSE} binary;
var x{PRODUCT_NUM, WAREHOUSE} >= 0; # Number of product to produce

# Model
maximize profit: sum{p in PRODUCT_NUM, w in WAREHOUSE} x[p,w]*product_price[p] #revenue
- sum{p in PRODUCT_NUM} (average_demand[p]- (sum{w in WAREHOUSE}x[p,w])) *10  #unmet demand
- sum{p in PRODUCT_NUM, m in MACHINE_NUM, w in WAREHOUSE} x[p,w]* machine_op_cost_per_min[m] *(average_duration[p,m]/60) #op cost per machine
- sum{w in WAREHOUSE} warehouse_op_cost[w]* used_this_warehouse_question_mark[w] #do we use this warehouse querstion mark
- sum {p in PRODUCT_NUM, m in MACHINE_NUM, w in WAREHOUSE} x[p,w]*25*(average_duration[p,m] /3600) #human labur cost(where do i get this job they get paid so much)
- sum{p in PRODUCT_NUM, r in RAW_MATERIAL, w in WAREHOUSE} x[p,w]* rm_cost[r]*rm_quantity[p,r];#raw materials cost

#raw material budget
subject to RM_Budget: sum{p in PRODUCT_NUM, r in RAW_MATERIAL, w in WAREHOUSE} x[p,w]*rm_cost[r]* rm_quantity[p,r] <=10000000;

#time constraint (how much each machine can run per day)
subject to time_constraint{m in MACHINE_NUM}: sum{p in PRODUCT_NUM, w in WAREHOUSE} x[p,w] *average_duration[p,m]<= 28*12*60*60;

#warehouse capacity constraint
subject to warehouse_capacity_constraint{w in WAREHOUSE}: sum{p in PRODUCT_NUM} x[p,w] <= warehouse_capacity[w]; 

#demand constraint (cannot product more than demand)
subject to demand_constraint{p in PRODUCT_NUM, w in WAREHOUSE}: x[p,w] <=average_demand[p];

#how much of each raw material is at our disposal
subject to raw_materials_capacity_constraint{r in RAW_MATERIAL}: sum{p in PRODUCT_NUM, w in WAREHOUSE}x[p,w]* rm_quantity[p,r]<= rm_capacity[r];

#this ensures that the binary var is 1 when warehouse w is used
subject to warehouse_usage_constraint_did_we_use_the_warehouse_question_mark{w in WAREHOUSE}:
	sum{p in PRODUCT_NUM} x[p,w] <= warehouse_capacity[w] * used_this_warehouse_question_mark[w];