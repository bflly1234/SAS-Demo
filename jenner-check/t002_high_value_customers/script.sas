/* stand-in for the empty MYDATA libname: two small input tables with the columns the script reads */
libname mydata ".";
data mydata.surv_data;
  length customer_ID $ 7;
  input customer_ID $ monthly_fee;
datalines;
1000037 39.99
1000074 19.99
1000111 19.99
1000148 19.99
1000185 19.99
1000222 29.99
1000259 59.99
1000296 29.99
1000333 39.99
1000370 19.99
1000407 39.99
1000444 19.99
1000481 39.99
1000518 39.99
1000555 19.99
1000592 39.99
1000629 19.99
1000666 29.99
1000703 19.99
1000740 39.99
1000777 59.99
1000814 59.99
1000851 39.99
1000888 39.99
1000925 19.99
1000962 19.99
1000999 29.99
1001036 59.99
1001073 39.99
1001110 39.99
1001147 29.99
1001184 29.99
1001221 29.99
1001258 59.99
1001295 29.99
1001332 59.99
1001369 59.99
1001406 59.99
1001443 59.99
1001480 19.99
;
run;

data mydata.tel;
  length customer_ID $ 7 market $ 5;
  input customer_ID $ TOT_REV_AMT cust_age market $;
datalines;
1000037 122.96 43 North
1000074 105.87 24 East
1000111 117.81 31 North
1000148 53.54 22 South
1000185 69.39 21 North
1000222 80.13 55 North
1000259 1.69 32 North
1000296 34.1 27 North
1000333 70.63 61 South
1000370 73.52 58 South
1000407 8.15 63 North
1000444 78.57 49 West
1000481 57.86 47 East
1000518 28.54 29 South
1000555 72.55 51 West
1000592 93.48 36 North
1000629 64.11 28 East
1000666 120.99 44 North
1000703 98.22 54 East
1000740 88.86 56 West
1000777 4.28 23 East
1000814 89.1 22 North
1000851 82.36 61 West
1000888 91.74 74 East
1000925 121.99 40 South
1000962 61.65 31 East
1000999 94.68 43 West
1001036 5.88 46 West
1001073 114.26 70 West
1001110 90.36 40 West
1001147 15.37 29 South
1001184 83.9 18 West
1001221 30.47 18 South
1001258 67.17 57 East
1001295 88.22 50 North
1001332 116.44 67 West
1001369 48.86 24 West
1001406 3.4 22 South
1001443 16.91 39 North
1001480 -4.97 27 North
;
run;

proc sort data=mydata.surv_data out=surv_data(drop=monthly_fee);
by customer_ID;
run;
proc sort data=mydata.tel out=tel;
by customer_ID;
run;

data tel;
  set tel;
  new=put(customer_ID,$7.);
  drop customer_ID;
  rename new=customer_ID;
  run;
data tel_data;
merge surv_data(in=a) tel(in=b); 
by customer_ID;
run;

proc sql;
 create table tel_data as
   select a.*, b.*
   from surv_data as a ,
        tel as b
   where input(a.customer_ID, best12.)=b.customer_ID;
   quit;

/*The distribution of revenue*/
 proc univariate data=tel_data ;
    var TOT_REV_AMT;
	histogram TOT_REV_AMT/normal(mu=est sigma=est);
	run;

data tel_data_1;
	set tel_data;
	if tot_rev_amt lt 0 then rev_class="1: <$0"; else
	if tot_rev_amt le 25 then rev_class="2: $0-$25"; else
	if tot_rev_amt le 45 then rev_class="3: $25.01-$45"; else
	if tot_rev_amt le 70 then rev_class="4: $45.01-$70"; else
	if tot_rev_amt le 100 then rev_class="5: $70.1-$100"; 
     else rev_class="6: $100+";
Run;

/*Distribution of Customer age*/
 proc univariate data=tel_data ;
    var cust_age;
	histogram cust_age/normal(mu=est sigma=est);
	run;

data tel_data_1;
	set tel_data;
	length rev_class age_class $ 30.;
	if tot_rev_amt lt 0 then rev_class="1: <$0"; else
	if tot_rev_amt le 25 then rev_class="2: $0-$25"; else
	if tot_rev_amt le 45 then rev_class="3: $25.01-$45"; else
	if tot_rev_amt le 70 then rev_class="4: $45.01-$70"; else
	if tot_rev_amt le 100 then rev_class="5: $70.1-$100"; 
     else rev_class="6: $100+"; 
	 if cust_age le 24 then age_class="1: <=24"; else
     if cust_age le 30 then age_class="2: <=30"; else
	 if cust_age le 45 then age_class="3: <=45"; else
	 if cust_age le 60 then age_class="4: <=60"; else age_class="5: 60+";
	 run;

/*Analysis of Revenue vs age, revenue vs age*/
 
proc tabulate data=tel_data_1;
class age_class rev_class market;
table age_class= "Age" market="Region", rev_class=""*(n="Num of customers" colpctn="Percent of Row")  all="total";
run;


proc format;
picture pctf
low-high="009.99%"
;
run;

proc tabulate data=tel_data_1;
class age_class rev_class market;
table age_class= "Age" market="Region", rev_class=""*(n="Num of customers" colpctn="Percent of Row"*f=pctf.)  all="total";
run;
