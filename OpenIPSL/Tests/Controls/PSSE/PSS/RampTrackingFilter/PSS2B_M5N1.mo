within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2B_M5N1 "PSS2B with M = 5, N = 1: order 5, 6 in OpenIPSL 3.1.0"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B(pSS2B(M=5, N=1, T_8=0.5, T_9=0.1));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>PSS2B uses the same filter as PSS2A. The filter has order 5; in OpenIPSL 3.1.0 and earlier it had order 6. Against PSS/E 36.2.1 (case <code>ut_pss2b_m5n1</code>) the rms error of VOTHSG is 1.60e-4 pu with order 5 and 7.74e-3 pu with order 6.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2B_M5N1;
