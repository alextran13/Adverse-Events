/* Simulated adverse4: 20 subjects on Active Drug A, 30 on Placebo.
   Variable names follow "Project 1.2 code fixed.sas". */
data adverse4;
  length usubjid $8 trt $1 aebodsys aedecod $40;
  do i = 1 to 50;
    usubjid = cats('S', put(i, z3.));
    if i <= 20 then do; trt = 'a'; ord = 1; end;
    else do; trt = 'b'; ord = 2; end;
    if mod(i, 2) = 0 then do; aebodsys = 'GASTROINTESTINAL'; aedecod = 'NAUSEA'; end;
    else if mod(i, 5) = 0 then do; aebodsys = 'NERVOUS SYSTEM'; aedecod = 'HEADACHE'; end;
    else do; aebodsys = 'GASTROINTESTINAL'; aedecod = 'DIARRHOEA'; end;
    aetoxgr = '1';
    if mod(i, 3) = 0 then output;
    if mod(i, 3) ne 0 and mod(i, 2) = 0 then output;
  end;
  keep usubjid trt ord aebodsys aetoxgr aedecod;
run;

proc sql noprint;
select count(distinct usubjid) into :N1-:N2 from adverse4 group by ord order by ord;
quit;
%put N1=&N1 N2=&N2;
proc sql noprint;
create table pt as
select trt, aebodsys, aedecod, count(distinct usubjid) as N from adverse4
group by trt, aebodsys, aedecod;
quit;
proc sort data=pt; by aebodsys aedecod trt; run;
proc transpose data=pt out=pt_ ; id trt; by aebodsys aedecod; run;

/* as written: drug A percent uses &N2 */
data before;
  set pt_;
  length druga $100;
  if a = . then druga = '0';
  else if a = &N1 then druga = put(a, 3.)||" (100%)";
  else druga = put(a, 3.)||" ("||put(a/&N2*100, 4.1)||")";
run;
/* fixed: drug A percent uses &N1 */
data after;
  set pt_;
  length druga $100;
  if a = . then druga = '0';
  else if a = &N1 then druga = put(a, 3.)||" (100%)";
  else druga = put(a, 3.)||" ("||put(a/&N1*100, 4.1)||")";
run;
title "Before: drug A percent over N2 (placebo size)";
proc print data=before noobs; var aebodsys aedecod a druga; run;
title "After: drug A percent over N1 (drug A size)";
proc print data=after noobs; var aebodsys aedecod a druga; run;
