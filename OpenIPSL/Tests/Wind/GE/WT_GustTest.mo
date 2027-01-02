within OpenIPSL.Tests.Wind.GE;
model WT_GustTest "Type-3 wind turbine model from GE in a gust above the rated wind speed"
  extends WT_Test(windGenerator1(
      typ=2,
      tstart=5,
      tstop=25,
      wmag=6), pwFault1(t1=100, t2=100.1));
  annotation (experiment(StopTime=40), Documentation(info="<html>
<p>
Simulate for 40 seconds.
</p>
<p>
Variables of interest:
</p>
<ul>
<li><code>GE_WT_init.P</code></li>
<li><code>GE_WT_init.turbine_Model1.rotor_Model1.omega_turb</code></li>
<li><code>GE_WT_init.turbine_Model1.wind_Power_Model1.Theta</code></li>
</ul>
<p>
The wind speed rises from 14 to 20 m/s and falls back. The pitch control turns the blades out of the wind, and the
mechanical power and the turbine speed stay close to their rated values.
</p>
</html>"));
end WT_GustTest;
