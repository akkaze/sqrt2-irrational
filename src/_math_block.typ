#set page(width: auto, height: auto, margin: 1.5pt)
#set text(size: 12.5pt)
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"))
$ sqrt(2) "是有理数" <==> exists p q, q != 0 and (p/q)^2 = 2 $
#pagebreak()
$ (p/q)^2 = 2 $
#pagebreak()
$ p^2 = 2 q^2 $
#pagebreak()
$ forall n : "Nat", "Even" n or "Odd" n $
#pagebreak()
$ not ("Even" n and "Odd" n) $
#pagebreak()
$ "Even" n => "Even" (n dot n) $
#pagebreak()
$ "Odd" n => "Odd" (n dot n) $
#pagebreak()
$ "Even" (n dot n) => "Even" n $
#pagebreak()
$ forall q, forall p, p^2 = 2 q^2 => q = 0 $
#pagebreak()
$ (p, q) "是解" => (a, b) "是解" and b < q $
#pagebreak()
$ forall q, (forall m, m < q => P m) => P q $