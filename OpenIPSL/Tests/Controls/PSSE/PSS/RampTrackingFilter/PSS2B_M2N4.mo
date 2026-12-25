within OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter;
model PSS2B_M2N4 "PSS2B with M = 2, N = 4: order 8, 6 in OpenIPSL 3.1.0"
  extends OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B(pSS2B(M=2, N=4, T_8=0.5, T_9=0.1));
  annotation (experiment(StopTime=10, Interval=0.001, Tolerance=1e-08), Documentation(info="<html>
<p>M = 2, N = 4 is the setting of <code>PSS2B2</code> in <a href=\"modelica://OpenIPSL.Data.PowerPlant.Examples.IEEE421\"><code>Data.PowerPlant.Examples.IEEE421</code></a>, from IEEE Std 421.5. The filter has order 8; in OpenIPSL 3.1.0 and earlier it had order 6. Against PSS/E 36.2.1 (case <code>ut_pss2b_m2n4</code>) the rms error of VOTHSG is 5.47e-4 pu with order 8 and 7.83e-2 pu with order 6, the largest difference of these tests.</p>
<p>The test is <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.PSS2B\"><code>Tests.Controls.PSSE.PSS.PSS2B</code></a> with the values in its name; <a href=\"modelica://OpenIPSL.Tests.Controls.PSSE.PSS.RampTrackingFilter\"><code>RampTrackingFilter</code></a> explains what the tests show and compares them all.</p>
</html>"));
end PSS2B_M2N4;
