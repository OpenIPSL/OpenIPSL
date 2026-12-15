within OpenIPSL.Tests.Loads.PSSE;
model LoadBusFaultConstantPower "Bolted fault at the load bus: constant power"
  extends LoadBusFault(constantLoad(a=Complex(0, 0), b=Complex(0, 0)));
  annotation (
    experiment(
      StopTime=10,
      Interval=0.001,
      Tolerance=1e-06),
    Documentation(info="<html>
<p><a href=\"modelica://OpenIPSL.Tests.Loads.PSSE.LoadBusFault\">LoadBusFault</a> with the whole load as constant power, the part
that the characteristic reduces below <code>PQBRAK</code>.</p>
</html>"));
end LoadBusFaultConstantPower;
