within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9.Functions;
impure function getStates "Read the DLL states of an instance: the states its next step starts from"
  input Instance dll "DLL instance";
  input Integer n "Number of states to read (6)";
  output Real x[n] "The 6 double, 0 float and 0 int states, as Real, in this order";
  output Integer status "0 ok, -1 NULL instance, -2 size mismatch (x is then zero)";
  external "C" status = SCRX9_oipsl_getStates(dll, x, n)
    annotation (Library="SCRX9", LibraryDirectory="modelica://OpenIPSL/Resources/Library");
  annotation (Documentation(info="<html>
<p>
Copies the state arrays of the instance into <code>x</code>: the <code>NumDoubleStates</code> double states, then the <code>NumFloatStates</code> float states, then the <code>NumIntStates</code> int states (6, 0 and 0 for the library this package was generated from). Called after <a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9.Functions.step\">step</a>, these are the states the next step starts from. Handed to the constructor of <a href=\"modelica://OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated.SCRX9.Instance\">Instance</a> as <code>initialStates</code>, they make a new instance continue from here. The function is <code>impure</code> because its result depends on when it is called; it does not change the instance. The count is passed as the <code>Integer</code> input <code>n</code>, which the Modelica Language Specification 3.6, section 12.9.1.1, passes to C as <code>int</code>, the type the adapter declares for it.
</p>
</html>"));
end getStates;
