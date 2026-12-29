@component class First(uint W)
{
	@port struct
	{
		@input Bool a, b;
		@output
		{
			UInt!W sum;
			@reg Bool carry;
		}
		Bundle bundle;
	}
	@reg UInt!W state;
	Second child;
}

@component class Second
{
	@port struct { @reg @output Bool x; }
	struct Named { int y; }
}
__EOF__
First	1	c	{"detail": "component", "hardware": "component"}	11	179
port	3	s	{"access": "public", "class": "First", "detail": "ports", "hardware": "ports"}	40	142
a	5	v	{"access": "public", "class": "First", "struct": "port", "detail": "input Bool", "hardware": "input"}	59	65
b	5	v	{"access": "public", "class": "First", "struct": "port", "detail": "input Bool", "hardware": "input"}	67	69
sum	8	v	{"access": "public", "class": "First", "struct": "port", "detail": "output UInt!W", "hardware": "output"}	87	98
carry	9	v	{"access": "public", "class": "First", "struct": "port", "detail": "output register Bool", "hardware": "output register"}	107	118
bundle	11	v	{"access": "public", "class": "First", "struct": "port", "detail": "Bundle"}	125	139
state	13	v	{"access": "public", "class": "First", "detail": "register UInt!W", "hardware": "register"}	149	162
child	14	v	{"access": "public", "class": "First", "detail": "Second"}	164	177
Second	17	c	{"detail": "component", "hardware": "component"}	192	272
port	19	s	{"access": "public", "class": "Second", "detail": "ports", "hardware": "ports"}	214	245
x	19	v	{"access": "public", "class": "Second", "struct": "port", "detail": "output register Bool", "hardware": "output register"}	236	243
Named	20	s	{"access": "public", "class": "Second", "detail": "struct"}	247	270
y	20	v	{"access": "public", "class": "Second", "struct": "Named", "detail": "int"}	262	268
