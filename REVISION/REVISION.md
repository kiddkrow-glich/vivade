# Réviser le VHDL : méthode, modèles et exercices

## 1. La méthode : écrire, pas relire
Relire un code qu'on a sous les yeux donne l'impression de comprendre. À l'examen, tu pars d'une feuille blanche. Donc, pour chaque TP :

1. Lis le `LESSON.md` du TP **une seule fois**, en entier.
2. Ouvre le `.vhd` et **efface tout sauf l'`entity`**.
3. Réécris l'`architecture` toi-même, sans regarder.
4. Simule dans le projet Vivado du TP. Si le résultat est bon, c'est gagné. Sinon, lis le message d'erreur (voir la section 4) et corrige.
5. Seulement à la fin, compare avec la solution.

**Avant de commencer**, copie tout le dossier `vivade` sous le nom `vivade_solutions`. Tu effaces et réécris dans `vivade`, et tu compares avec `vivade_solutions`.

Ordre conseillé : TP1 → TP2 → TP3 → TP5 → TP6 → TP4 (le TP4 concerne surtout la carte, le VHDL y est simple).
Refais un TP le lendemain si tu as dû regarder la solution.

---

## 2. Tout tient dans 7 modèles
Tous les codes des 6 TP sont construits avec ces 7 « squelettes ». Apprends-les par cœur, comme des formules de maths.

### Modèle A : combinatoire avec des équations (TP1)
```vhdl
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity NOM is
    Port ( A, B : in  STD_LOGIC;
           Y    : out STD_LOGIC);
end NOM;

architecture Behavioral of NOM is
begin
    Y <= A xor B;
end Behavioral;
```

### Modèle B : combinatoire avec `case` (TP4 décodeur)
```vhdl
process (toutes, les, entrées, lues)
begin
    case SEL is
        when "00"   => Y <= ...;
        when "01"   => Y <= ...;
        when others => Y <= ...;     -- obligatoire
    end case;
end process;
```

### Modèle C : bascule / registre (TP3, TP6)
```vhdl
process (CLK, RST)                   -- RST dans la liste = asynchrone
begin
    if RST = '1' then
        Q <= '0';
    elsif CLK'event and CLK = '1' then
        Q <= D;
    end if;                          -- pas de else = mémoire
end process;
```
Reset **synchrone** : `process (CLK)` seul, et le `if RST` va **à l'intérieur** du front d'horloge.

### Modèle D : assembler des blocs (TP2, TP3, TP4, TP6)
```vhdl
architecture Structural of GRAND is
    component PETIT is
        Port ( ... );                -- copie de l'entity de PETIT
    end component;
    signal fil : STD_LOGIC;          -- fils internes
begin
    U1 : PETIT port map (A => X, Y => fil);
    U2 : PETIT port map (A => fil, Y => Z);
end Structural;
```
N blocs identiques : `for i in 0 to N-1 generate ... end generate;`

### Modèle E : calcul avec numeric_std (TP2, TP4)
```vhdl
use IEEE.NUMERIC_STD.ALL;
S <= std_logic_vector( unsigned('0' & A) + unsigned('0' & B) );
P <= std_logic_vector( unsigned(A) * unsigned(B) );
```

### Modèle F : machine à états en 3 parties (TP5)
```vhdl
type Etat is (A, B, C);
signal Etat_present, Etat_futur : Etat := A;
-- 1) registre :    modèle C avec Etat_present <= Etat_futur
-- 2) état futur :  process (entrées, Etat_present) + case Etat_present + un if par flèche
-- 3) sortie :      Moore : dout <= '1' when Etat_present = X else '0';
--                  Mealy : dout <= '1' when (Etat_present = X and din = '1') else '0';
```

### Modèle G : testbench (TP2 à TP6)
```vhdl
entity NOM_TB is
end NOM_TB;                          -- pas de Port
architecture Behavioral of NOM_TB is
    component NOM is Port ( ... ); end component;
    signal CLK_TB : STD_LOGIC := '0';            -- valeur de départ !
    signal A_TB   : STD_LOGIC;
begin
    DUT : NOM port map (A => A_TB, CLK => CLK_TB, ...);

    clk : process                                 -- horloge
    begin
        wait for 10 ns;
        CLK_TB <= not CLK_TB;
    end process;

    stim : process                                -- stimuli
    begin
        A_TB <= '0'; wait for 20 ns;
        A_TB <= '1'; wait for 20 ns;
        wait;                                     -- stop
    end process;
end Behavioral;
```
Lecture d'un fichier : voir `Half_ADD_TB.vhd` (TP2). Retiens surtout `readline`, `read`, `write`, `writeline`, et les 3 lignes `use ... TEXTIO`.

---

## 3. Du schéma au code : les 4 questions à se poser
Face à un énoncé, réponds dans l'ordre :

1. **Quelles sont les entrées et les sorties, et sur combien de bits ?** → tu écris l'`entity`. 1 bit = `STD_LOGIC`, n bits = `STD_LOGIC_VECTOR (n-1 downto 0)`.
2. **Y a-t-il une horloge (mémoire) ?**
   * Non → combinatoire : modèle A (équations), B (`case`) ou E (calcul).
   * Oui → séquentiel : modèle C. Si l'énoncé parle d'**états** ou d'un **diagramme avec des cercles**, c'est le modèle F.
3. **L'énoncé dit « en utilisant le composant X » ?** → modèle D (`component` + `port map`).
4. **On doit vérifier ?** → modèle G.

---

## 4. Les erreurs que tu vas rencontrer (et leur cause)
| Ce que tu vois | Cause probable |
|---|---|
| `cannot read from 'out' object` | Tu lis une sortie (`Q`) dans l'architecture. Crée un `signal` interne et fais `Q <= signal;` à la fin. |
| `syntax error near "end"` | Il manque un `;`, un `end if;` ou un `end case;` juste avant. |
| `type of ... is incompatible` | Tu mélanges `STD_LOGIC` et `STD_LOGIC_VECTOR`, ou des tailles différentes (4 bits ← 5 bits), ou `unsigned` sans conversion. |
| `'+' ... no feasible entries` | Tu additionnes des `STD_LOGIC_VECTOR`. Il faut `unsigned(...)` et `use IEEE.NUMERIC_STD.ALL;`. |
| `case statement does not cover all choices` | Il manque `when others =>`. |
| L'horloge reste à `U` en simulation | Pas de valeur de départ : `signal CLK_TB : STD_LOGIC := '0';` |
| Sorties à `U` au début | Normal avant le premier front d'horloge ou le premier reset. |
| `cannot open file input_file.txt` | Ajoute le `.txt` aux Simulation Sources, ou mets le chemin complet avec des `/`. |
| Le résultat ne change jamais | Liste de sensibilité incomplète, ou testbench sans `wait for`. |
| `'0'` et `"0"` | `'0'` = 1 bit (`STD_LOGIC`). `"0000"` = vecteur. Jamais l'inverse. |

---

## 5. Exercices nouveaux (corrigés dans `corriges/`)
Ils ne sont pas dans les TP. Fais-les sans regarder, simule, puis compare. Tous les corrigés ont été compilés, et ceux des exercices 2, 5 et 6 ont aussi été simulés.

| # | Énoncé | Modèle | Corrigé |
|---|---|---|---|
| 1 | **Porte majorité** : 3 entrées A, B, C, sortie Y = 1 si au moins 2 entrées valent 1. | A | `ex1_majorite.vhd` |
| 2 | **Multiplexeur 4→1** : entrée `E` sur 4 bits, `SEL` sur 2 bits. Y = E(SEL). | B | `ex2_mux4.vhd` |
| 3 | **Registre 4 bits avec enable** : reset asynchrone RST (actif à 1). Au front montant, Q prend D seulement si EN = 1. | C | `ex3_registre4.vhd` |
| 4 | **Additionneur 8 bits** avec 8 `full_adder` du TP2 (sortie 9 bits). | D + generate | `ex4_add8.vhd` |
| 5 | **Compteur synchrone modulo 10** (0 à 9 puis 0) avec `numeric_std`. Astuce : un `signal cnt : unsigned (3 downto 0);` et `cnt <= cnt + 1;`. | C + E | `ex5_compteur10.vhd` |
| 6 | **Détecteur de la séquence « 110 »** en machine de Moore. Dessine d'abord le diagramme (4 états). | F | `ex6_det110.vhd` |
| 7 | **Testbench** du multiplexeur de l'exercice 2 : fixe E = "1010" et essaie les 4 valeurs de SEL. | G | `ex7_mux4_TB.vhd` |

Pour tester un exercice : crée un projet Vivado vide (voir le README principal), ajoute ton fichier et simule. Pour l'exercice 4, ajoute aussi `Half_ADD.vhd` et `full_adder.vhd` du TP2.

Pour aller plus loin, écris toi-même un testbench pour les exercices 3, 5 et 6 (modèle G). C'est le meilleur entraînement, parce qu'il t'oblige à prévoir le résultat attendu.

---

## 6. Checklist avant l'examen
Tu sais écrire **sans regarder** :
- [ ] une `entity` avec des entrées/sorties 1 bit et n bits
- [ ] une équation logique (`and`, `or`, `xor`, `not`)
- [ ] un `process` avec `case` et `when others`
- [ ] une bascule D avec reset asynchrone, et la version synchrone
- [ ] un `component` + `port map`, et un `for ... generate`
- [ ] une addition avec `numeric_std` (avec le `'0' &` pour la retenue)
- [ ] une machine à états en 3 parties, et dire si elle est Mealy ou Moore
- [ ] un testbench avec une horloge et des stimuli
- [ ] expliquer pourquoi on utilise un `signal` interne au lieu de lire une sortie
