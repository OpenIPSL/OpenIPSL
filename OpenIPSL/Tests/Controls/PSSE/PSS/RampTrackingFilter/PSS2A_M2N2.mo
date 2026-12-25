within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2A_M2N2 "PSS2A with M = 2, N = 2: order 4 in both forms (control)"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A(pSS2A(T_w1=5, M=2, N=2));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>M = N = 2 is the one setting with the filter in use where M&middot;N = M + N: both forms have order 4 and give the same result. Against PSS/E 36.2.1 (case <code>ut_pss2a_m2n2</code>) the rms error of VOTHSG is 9.75e-5 pu with either. A test with these values cannot show the order.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2A\"><code>Tests.Controls.PSSE.PSS.PSS2A</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2A_M2N2;
