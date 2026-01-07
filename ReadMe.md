# 🇪🇺 Wydatki na kulturę w Europie (Eurostat + Shiny)

Interaktywny projekt analityczny prezentujący wydatki publiczne na
kulturę w krajach europejskich.  
Dane pochodzą z Eurostatu i obejmują m.in.:

-   wydatki publiczne na kulturę (COFOG)  
-   populację (demo\_pjan)  
-   PKB (nama\_10\_gdp)  
-   wskaźniki pochodne:
    -   wydatki na kulturę per capita  
    -   udział kultury w budżecie publicznym  
    -   udział kultury w PKB  
    -   zmiana rok do roku (YoY)

Projekt zawiera aplikację **Shiny**, która umożliwia:

-   wybór dwóch krajów do porównania  
-   wybór wskaźnika  
-   analizę trendów  
-   wizualizację zmian rok do roku  
-   przegląd danych w tabeli

------------------------------------------------------------------------

## 📊 Źródła danych (Eurostat)

Projekt korzysta z następujących tabel Eurostatu:

<table>
<thead>
<tr class="header">
<th>Tabela</th>
<th>Opis</th>
<th>Kod</th>
</tr>
</thead>
<tbody>
<tr class="odd">
<td>Wydatki publiczne wg COFOG</td>
<td>kultura i rekreacja</td>
<td><code>gov_10a_exp</code></td>
</tr>
<tr class="even">
<td>Populacja</td>
<td>populacja 1 stycznia</td>
<td><code>demo_pjan</code></td>
</tr>
<tr class="odd">
<td>PKB</td>
<td>PKB w cenach bieżących</td>
<td><code>nama_10_gdp</code></td>
</tr>
</tbody>
</table>

Dane pobierane są bezpośrednio z API Eurostatu za pomocą pakietu
**eurostat**.

------------------------------------------------------------------------

## 🧮 Metodologia

W projekcie obliczane są następujące wskaźniki:

### **1. Wydatki na kulturę per capita**

$$
\text{culture\\per\\capita} = \frac{\text{culture} \cdot 1\\000\\000}{\text{population}}
$$

### **2. Udział kultury w budżecie publicznym**

$$
\text{share\\budget} = \frac{\text{culture}}{\text{total}} \cdot 100
$$

### **3. Udział kultury w PKB**

$$
\text{culture\\gdp\\share} = \frac{\text{culture}}{\text{gdp}} \cdot 100
$$

### **4. Zmiana rok do roku (YoY)**

$$
\text{culture\\yoy} = \frac{\text{culture}\_{t} - \text{culture}\_{t-1}}{\text{culture}\_{t-1}} \cdot 100
$$

------------------------------------------------------------------------

## 🖥️ Aplikacja Shiny

Aplikacja umożliwia:

-   wybór dwóch krajów do porównania  
-   wybór wskaźnika (per capita, % PKB, udział w budżecie, YoY)  
-   wykres trendu dla dwóch krajów  
-   wykres YoY dla jednego kraju  
-   tabelę danych

### Uruchomienie aplikacji

W R:

\`\`\`r shiny::runApp(“app.R”)
