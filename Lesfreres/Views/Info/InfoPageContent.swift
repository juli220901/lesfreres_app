//
//  InfoPageContent.swift
//  Lesfreres
//
//  Inhalt der Info-Seiten (aus pages/).
//

import Foundation

struct InfoPage: Identifiable {
    let id = UUID()
    let title: String
    let sections: [InfoSection]
}

struct InfoSection: Identifiable {
    let id = UUID()
    let heading: String?
    let paragraphs: [String]
}

enum InfoPageContent {
    static let allPages: [InfoPage] = [
        agb,
        datenschutz,
        impressum,
        hilfe,
        retouren,
        versand,
        ueberUns
    ]

    static let agb = InfoPage(title: "AGB", sections: [
        InfoSection(heading: "Allgemeine Geschäftsbedingungen", paragraphs: []),
        InfoSection(heading: "§ 1 Geltungsbereich", paragraphs: [
            "(1) Diese Allgemeinen Verkaufsbedingungen (im Folgenden: AGB) gelten für alle über unseren Online-Shop geschlossenen Verträge zwischen uns, Les Freres, Dorfstr. 32, 88079 Kressbronn, vertreten durch Julius Großmann, und Ihnen als unseren Kunden. Die AGB gelten unabhängig davon, ob Sie Verbraucher, Unternehmer oder Kaufmann sind. Die Lieferung erfolgt ausschließlich nach Deutschland, Österreich und in die Schweiz.",
            "(2) Alle zwischen Ihnen und uns im Zusammenhang mit dem Vertrag getroffenen Vereinbarungen ergeben sich insbesondere aus diesen Verkaufsbedingungen, unserer schriftlichen Auftragsbestätigung und unserer Annahmeerklärung.",
            "(3) Maßgebend ist die jeweils bei Abschluss des Vertrags gültige Fassung der AGB.",
            "(4) Abweichende Bedingungen des Kunden akzeptieren wir nicht. Dies gilt auch, wenn wir der Einbeziehung nicht ausdrücklich widersprechen.",
            "(5) Der Kunde ist Verbraucher, soweit der Zweck der georderten Lieferungen und Leistungen nicht überwiegend seiner gewerblichen oder selbständigen beruflichen Tätigkeit zugerechnet werden kann. Dagegen ist Unternehmer jede natürliche oder juristische Person oder rechtsfähige Personengesellschaft, die beim Abschluss des Vertrags in Ausübung ihrer gewerblichen oder selbständigen beruflichen Tätigkeit handelt."
        ]),
        InfoSection(heading: "§ 2 Vertragsschluss", paragraphs: [
            "(1) Die Präsentation und Bewerbung von Artikeln in unserem Online-Shop stellen kein bindendes Angebot zum Abschluss eines Kaufvertrags dar.",
            "(2) Mit dem Absenden einer Bestellung über den Online-Shop durch Anklicken des Kaufens-Buttons geben Sie eine rechtsverbindliche Bestellung ab. Sie sind an die Bestellung für die Dauer von zwei (2) Wochen nach Abgabe der Bestellung gebunden; Ihr gegebenenfalls bestehendes Recht, Ihre Bestellung zu widerrufen, bleibt hiervon unberührt.",
            "(3) Wir werden den Zugang Ihrer über unseren Online-Shop abgegebenen Bestellung unverzüglich per E-Mail bestätigen. In einer solchen E-Mail liegt noch keine verbindliche Annahme der Bestellung, es sei denn, darin wird neben der Bestätigung des Zugangs zugleich die Annahme erklärt.",
            "(4) Ein Vertrag kommt erst zustande, wenn wir Ihre Bestellung durch eine Annahmeerklärung oder durch die Lieferung der bestellten Artikel annehmen. Mit der Auftragsbestätigung oder in einer separaten E-Mail, jedoch spätestens bei Lieferung der Ware, wird Ihnen der Vertragstext bestehend aus Bestellung, AGB und Auftragsbestätigung von uns auf einem dauerhaften Datenträger zugesandt.",
            "(5) Bestellungen von Lieferungen ins Ausland sind nur innerhalb der DACH-Region möglich.",
            "(6) Sollte die Lieferung der von Ihnen bestellten Ware nicht möglich sein, etwa weil die entsprechende Ware nicht auf Lager ist, sehen wir von einer Annahmeerklärung ab. In diesem Fall kommt ein Vertrag nicht zustande. Wir werden Sie darüber unverzüglich informieren und bereits erhaltene Gegenleistungen unverzüglich zurückerstatten.",
            "(7) Der Vertragsschluss erfolgt in deutscher Sprache."
        ]),
        InfoSection(heading: "§ 3 Lieferbedingungen und Vorbehalt der Vorkassezahlung", paragraphs: [
            "(1) Wir sind zu Teillieferungen berechtigt, soweit dies für Sie zumutbar ist.",
            "(2) Die Lieferfrist beträgt circa 3–4 Werktage innerhalb Deutschlands, soweit nichts anderes vereinbart wurde. Sie beginnt – vorbehaltlich der Regelung in Abs. 3 – mit Vertragsschluss.",
            "(3) Bei Bestellungen von Kunden mit Wohn- oder Geschäftssitz im Ausland oder bei begründeten Anhaltspunkten für ein Zahlungsausfallrisiko behalten wir uns vor, erst nach Erhalt des Kaufpreises nebst Versandkosten zu liefern (Vorkassevorbehalt). Falls wir von dem Vorkassevorbehalt Gebrauch machen, werden wir Sie unverzüglich unterrichten. In diesem Fall beginnt die Lieferfrist mit Bezahlung des Kaufpreises und der Versandkosten.",
            "(4) Aufgrund der individuellen Gestaltung der Produkte im Online-Editor können minimale Unterschiede zwischen den erstellten Designs und den tatsächlich gelieferten Ketten auftreten. Dazu gehören beispielsweise eine Perle in der falschen Reihenfolge oder der Einsatz einer anderen Perle als ursprünglich ausgewählt. Die Perlen sind nicht zu 100 % identisch zu den Bildern im Online-Shop und können leicht abweichen.",
            "(5) Bitte beachten Sie, dass die gelieferten Ketten nicht mit Wasser in Berührung gebracht werden sollten, da dies die Materialien beschädigen und die Lebensdauer des Produkts erheblich verkürzen kann."
        ]),
        InfoSection(heading: "Widerrufsrecht für Verbraucher", paragraphs: [
            "(1) Verbrauchern steht grundsätzlich ein Widerrufsrecht zu.",
            "(2) Nähere Informationen zum Widerrufsrecht, einschließlich der Bedingungen, Fristen und Verfahren für die Ausübung des Widerrufsrechts, finden Sie auf unserer Unterseite für Retouren.",
            "(3) Ein Muster-Widerrufsformular sowie die vollständige Widerrufsbelehrung sind über unsere Unterseite für Retouren zugänglich."
        ]),
        InfoSection(heading: "§ 4 Preise und Versandkosten", paragraphs: [
            "(1) Sämtliche Preisangaben in unserem Online-Shop sind Bruttopreise inklusive der gesetzlichen Umsatzsteuer und verstehen sich zuzüglich anfallender Versandkosten.",
            "(2) Die Versandkosten sind in unseren Preisangaben in unserem Online-Shop angegeben. Der Preis einschließlich Umsatzsteuer und anfallender Versandkosten wird außerdem in der Bestellmaske angezeigt, bevor Sie die Bestellung absenden.",
            "(3) Wenn wir Ihre Bestellung durch Teillieferungen erfüllen, entstehen Ihnen nur für die erste Teillieferung Versandkosten. Erfolgen die Teillieferungen auf Ihren Wunsch, berechnen wir für jede Teillieferung Versandkosten.",
            "(4) Wenn Sie Ihre Vertragserklärung wirksam widerrufen, können Sie unter den gesetzlichen Voraussetzungen die Erstattung bereits bezahlter Kosten für den Versand zu Ihnen (Hinsendekosten) verlangen."
        ]),
        InfoSection(heading: "§ 5 Zahlungsbedingungen, Aufrechnung und Zurückbehaltungsrecht", paragraphs: [
            "(1) Der Kaufpreis und die Versandkosten sind spätestens binnen zwei (2) Wochen ab Zugang unserer Rechnung zu bezahlen.",
            "(2) Sie können den Kaufpreis und die Versandkosten nach Ihrer Wahl nur mit den von uns angebotenen Zahlungsmöglichkeiten bezahlen.",
            "(3) Sie sind nicht berechtigt, gegenüber unseren Forderungen aufzurechnen, es sei denn, Ihre Gegenansprüche sind rechtskräftig festgestellt oder unbestritten. Sie sind zur Aufrechnung gegenüber unseren Forderungen auch berechtigt, wenn Sie Mängelrügen oder Gegenansprüche aus demselben Kaufvertrag geltend machen.",
            "(4) Als Käufer dürfen Sie ein Zurückbehaltungsrecht nur dann ausüben, wenn Ihr Gegenanspruch aus demselben Kaufvertrag herrührt."
        ]),
        InfoSection(heading: "§ 6 Eigentumsvorbehalt", paragraphs: [
            "Die gelieferte Ware bleibt bis zur vollständigen Bezahlung des Kaufpreises in unserem Eigentum."
        ]),
        InfoSection(heading: "§ 7 Gewährleistung", paragraphs: [
            "(1) Wir haften für Sach- oder Rechtsmängel gelieferter Artikel nach den geltenden gesetzlichen Vorschriften, insbesondere §§ 434 ff. BGB. Die Verjährungsfrist für gesetzliche Mängelansprüche beträgt zwei Jahre und beginnt mit der Ablieferung der Ware.",
            "(2) Etwaige von uns gegebene Verkäufergarantien für bestimmte Artikel oder von den Herstellern bestimmter Artikel eingeräumte Herstellergarantien treten neben die Ansprüche wegen Sach- oder Rechtsmängeln im Sinne von Abs. 1. Einzelheiten des Umfangs solcher Garantien ergeben sich aus den Garantiebedingungen, die den Artikeln gegebenenfalls beiliegen."
        ]),
        InfoSection(heading: "§ 8 Haftung", paragraphs: [
            "(1) Wir haften Ihnen gegenüber in allen Fällen vertraglicher und außervertraglicher Haftung bei Vorsatz und grober Fahrlässigkeit nach Maßgabe der gesetzlichen Bestimmungen auf Schadensersatz oder Ersatz vergeblicher Aufwendungen.",
            "(2) In sonstigen Fällen haften wir – soweit in Abs. 3 nicht abweichend geregelt – nur bei Verletzung einer Vertragspflicht, deren Erfüllung die ordnungsgemäße Durchführung des Vertrags überhaupt erst ermöglicht und auf deren Einhaltung Sie als Kunde regelmäßig vertrauen dürfen (sogenannte Kardinalpflicht), und zwar beschränkt auf den Ersatz des vorhersehbaren und typischen Schadens. In allen übrigen Fällen ist unsere Haftung vorbehaltlich der Regelung in Abs. 3 ausgeschlossen.",
            "(3) Unsere Haftung für Schäden aus der Verletzung des Lebens, des Körpers oder der Gesundheit und nach dem Produkthaftungsgesetz bleibt von den vorstehenden Haftungsbeschränkungen und -ausschlüssen unberührt.",
            "(4) Die Einschränkungen der Abs. 1 und 2 gelten auch zugunsten der gesetzlichen Vertreter und unserer Erfüllungsgehilfen, wenn Ansprüche direkt gegen diese geltend gemacht werden."
        ]),
        InfoSection(heading: "§ 9 Urheberrechte", paragraphs: [
            "Wir haben an allen Bildern, Filmen und Texten, die in unserem Online-Shop veröffentlicht werden, Urheberrechte. Eine Verwendung der Bilder, Filme und Texte ist ohne unsere ausdrückliche Zustimmung nicht gestattet."
        ]),
        InfoSection(heading: "§ 10 Streitschlichtung, Anwendbares Recht und Gerichtsstand", paragraphs: [
            "(1) Wir nehmen an keinem Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle im Sinne des Verbraucherstreitbeilegungsgesetzes teil.",
            "(2) Es gilt das Recht der Bundesrepublik Deutschland unter Ausschluss des UN-Kaufrechts. Wenn Sie die Bestellung als Verbraucher abgegeben haben und zum Zeitpunkt Ihrer Bestellung Ihren gewöhnlichen Aufenthalt in einem anderen Land haben, bleibt die Anwendung zwingender Rechtsvorschriften dieses Landes von der in Satz 1 getroffenen Rechtswahl unberührt.",
            "(3) Wenn Sie Kaufmann sind und Ihren Sitz zum Zeitpunkt der Bestellung in Deutschland haben, ist ausschließlicher Gerichtsstand der Sitz des Verkäufers. Im Übrigen gelten für die örtliche und die internationale Zuständigkeit die anwendbaren gesetzlichen Bestimmungen."
        ]),
        InfoSection(heading: "§ 11 Gutscheinbedingungen", paragraphs: [
            "Es kann lediglich ein Gutschein-Code gleichzeitig verwendet werden. Mehrere Gutschein-Codes sind nicht kombinierbar."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Alle Rechte vorbehalten."])
    ])

    static let datenschutz = InfoPage(title: "Datenschutz", sections: [
        InfoSection(heading: "Datenschutzerklärung", paragraphs: []),
        InfoSection(heading: "1. Datenschutz auf einen Blick", paragraphs: []),
        InfoSection(heading: "Allgemeine Hinweise", paragraphs: [
            "Die folgenden Hinweise geben einen einfachen Überblick darüber, was mit Ihren personenbezogenen Daten passiert, wenn Sie diese Website besuchen. Personenbezogene Daten sind alle Daten, mit denen Sie persönlich identifiziert werden können. Ausführliche Informationen zum Thema Datenschutz entnehmen Sie unserer unter diesem Text aufgeführten Datenschutzerklärung."
        ]),
        InfoSection(heading: "Datenerfassung auf dieser Website", paragraphs: []),
        InfoSection(heading: "Wer ist verantwortlich für die Datenerfassung?", paragraphs: [
            "Die Datenverarbeitung auf dieser Website erfolgt durch den Websitebetreiber. Dessen Kontaktdaten können Sie dem Abschnitt „Hinweis zur verantwortlichen Stelle“ in dieser Datenschutzerklärung entnehmen."
        ]),
        InfoSection(heading: "Wie erfassen wir Ihre Daten?", paragraphs: [
            "Ihre Daten werden zum einen dadurch erhoben, dass Sie uns diese mitteilen. Hierbei kann es sich z. B. um Daten handeln, die Sie in ein Kontaktformular eingeben.",
            "Andere Daten werden automatisch oder nach Ihrer Einwilligung beim Besuch der Website durch unsere IT-Systeme erfasst. Das sind vor allem technische Daten (z. B. Internetbrowser, Betriebssystem oder Uhrzeit des Seitenaufrufs). Die Erfassung dieser Daten erfolgt automatisch, sobald Sie diese Website betreten."
        ]),
        InfoSection(heading: "Wofür nutzen wir Ihre Daten?", paragraphs: [
            "Ein Teil der Daten wird erhoben, um eine fehlerfreie Bereitstellung der Website zu gewährleisten. Andere Daten können zur Analyse Ihres Nutzerverhaltens verwendet werden."
        ]),
        InfoSection(heading: "Welche Rechte haben Sie bezüglich Ihrer Daten?", paragraphs: [
            "Sie haben jederzeit das Recht, unentgeltlich Auskunft über Herkunft, Empfänger und Zweck Ihrer gespeicherten personenbezogenen Daten zu erhalten. Sie haben außerdem ein Recht, die Berichtigung oder Löschung dieser Daten zu verlangen. Wenn Sie eine Einwilligung zur Datenverarbeitung erteilt haben, können Sie diese Einwilligung jederzeit für die Zukunft widerrufen. Außerdem haben Sie das Recht, unter bestimmten Umständen die Einschränkung der Verarbeitung Ihrer personenbezogenen Daten zu verlangen. Des Weiteren steht Ihnen ein Beschwerderecht bei der zuständigen Aufsichtsbehörde zu.",
            "Hierzu sowie zu weiteren Fragen zum Thema Datenschutz können Sie sich jederzeit an uns wenden."
        ]),
        InfoSection(heading: "2. Hosting – Amazon Web Services (AWS)", paragraphs: [
            "Anbieter ist die Amazon Web Services EMEA SARL, 38 Avenue John F. Kennedy, 1855 Luxemburg (nachfolgend AWS).",
            "Wenn Sie unsere Website besuchen, werden Ihre personenbezogenen Daten auf den Servern von AWS verarbeitet. Hierbei können auch personenbezogene Daten an das Mutterunternehmen von AWS in die USA übermittelt werden. Die Datenübertragung in die USA wird auf die EU-Standardvertragsklauseln gestützt.",
            "Die Verwendung von AWS erfolgt auf Grundlage von Art. 6 Abs. 1 lit. f DSGVO. Wir haben einen Vertrag über Auftragsverarbeitung (AVV) zur Nutzung des oben genannten Dienstes geschlossen."
        ]),
        InfoSection(heading: "3. Allgemeine Hinweise und Pflichtinformationen", paragraphs: []),
        InfoSection(heading: "Hinweis zur verantwortlichen Stelle", paragraphs: [
            "Die verantwortliche Stelle für die Datenverarbeitung auf dieser Website ist:",
            "Julius Großmann\nDorfstraße 32\n88079 Kressbronn",
            "Verantwortliche Stelle ist die natürliche oder juristische Person, die allein oder gemeinsam mit anderen über die Zwecke und Mittel der Verarbeitung von personenbezogenen Daten entscheidet."
        ]),
        InfoSection(heading: "Speicherdauer", paragraphs: [
            "Soweit innerhalb dieser Datenschutzerklärung keine speziellere Speicherdauer genannt wurde, verbleiben Ihre personenbezogenen Daten bei uns, bis der Zweck für die Datenverarbeitung entfällt. Wenn Sie ein berechtigtes Löschersuchen geltend machen oder eine Einwilligung zur Datenverarbeitung widerrufen, werden Ihre Daten gelöscht, sofern wir keine anderen rechtlich zulässigen Gründe für die Speicherung haben (z. B. steuer- oder handelsrechtliche Aufbewahrungsfristen)."
        ]),
        InfoSection(heading: "Widerruf Ihrer Einwilligung", paragraphs: [
            "Viele Datenverarbeitungsvorgänge sind nur mit Ihrer ausdrücklichen Einwilligung möglich. Sie können eine bereits erteilte Einwilligung jederzeit widerrufen. Die Rechtmäßigkeit der bis zum Widerruf erfolgten Datenverarbeitung bleibt vom Widerruf unberührt."
        ]),
        InfoSection(heading: "Widerspruchsrecht (Art. 21 DSGVO)", paragraphs: [
            "Wenn die Datenverarbeitung auf Grundlage von Art. 6 Abs. 1 lit. e oder f DSGVO erfolgt, haben Sie jederzeit das Recht, aus Gründen, die sich aus Ihrer besonderen Situation ergeben, gegen die Verarbeitung Ihrer personenbezogenen Daten Widerspruch einzulegen. Wenn Sie Widerspruch einlegen, werden wir Ihre betroffenen personenbezogenen Daten nicht mehr verarbeiten, es sei denn, wir können zwingende schutzwürdige Gründe für die Verarbeitung nachweisen."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Alle Rechte vorbehalten.", "Newsletter-Abmeldung: Bitte nutzen Sie hierfür die Website."])
    ])

    static let impressum = InfoPage(title: "Impressum", sections: [
        InfoSection(heading: "Impressum", paragraphs: []),
        InfoSection(heading: "Angaben gemäß § 5 TMG", paragraphs: [
            "Les Freres\nDorfstraße 32\n88079 Kressbronn",
            "E-Mail: support@lesfreres.de",
            "Geschäftsführer: Julius Großmann"
        ]),
        InfoSection(heading: "Plattform der EU-Kommission zur Online-Streitbeilegung", paragraphs: [
            "http://ec.europa.eu/consumers/odr",
            "Wir sind zur Teilnahme an einem Streitbeilegungsverfahren vor einer Verbraucherschlichtungsstelle weder verpflichtet noch bereit."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Alle Rechte vorbehalten."])
    ])

    static let hilfe = InfoPage(title: "Hilfe / Support", sections: [
        InfoSection(heading: "Support", paragraphs: [
            "Wenn Sie ein Anliegen oder Fragen zu Ihrer Bestellung haben, wenden Sie sich gerne an uns. Wir kümmern uns schnellstmöglich um die Bearbeitung Ihrer Anfrage.",
            "Schreiben Sie uns direkt eine E-Mail an: support@lesfreres.de"
        ]),
        InfoSection(heading: nil, paragraphs: [
            "© 2024 Les Freres. Alle Rechte vorbehalten."
        ])
    ])

    static let retouren = InfoPage(title: "Retouren", sections: [
        InfoSection(heading: "Rücksendungen", paragraphs: [
            "Alle Artikel können innerhalb von 14 Tagen nach Ankunft zurückgesendet werden. Zurückgesendete Waren müssen sich in ihrem ursprünglichen Zustand befinden und dürfen nicht beschädigt und/oder benutzt sein. Leider können wir keine Rückerstattungen für Artikel ausstellen, die bei Ankunft in unserer Rücksendeabteilung beschädigt oder benutzt sind.",
            "Wir empfehlen für Ihre Rücksendung den DHL Premium Versand zu nutzen. Wir übernehmen keine Versandkosten oder Steuergebühren, die mit Rücksendungen jeglicher Art verbunden sind. Bitte folgen Sie für Rücksendungen den Anweisungen auf unserem Rücksendeformular (auf der Website verfügbar)."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Alle Rechte vorbehalten."])
    ])

    static let versand = InfoPage(title: "Versand", sections: [
        InfoSection(heading: "Versand", paragraphs: [
            "Alle Pakete werden aus Baden-Württemberg, Deutschland verschickt. Die Versandkosten werden im Checkout basierend auf Ihrem Standort berechnet.",
            "Ab einem Einkaufswert von 30 € ist der Versand kostenlos."
        ]),
        InfoSection(heading: "Geschätzte Lieferzeiten", paragraphs: [
            "Deutschland: 3–4 Tage",
            "Schweiz: 4–5 Tage",
            "Österreich: 5 Tage"
        ]),
        InfoSection(heading: "Hinweis", paragraphs: [
            "Bitte beachten Sie, dass Les Freres keine Verantwortung für zusätzliche Kosten wie Zoll- oder Steuergebühren übernimmt. Wir übernehmen auch keine Versandkosten für Rücksendungen, die durch unbezahlte Zoll-/Steuergebühren entstehen."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Alle Rechte vorbehalten."])
    ])

    static let ueberUns = InfoPage(title: "Über uns", sections: [
        InfoSection(heading: "Willkommen bei Les Freres", paragraphs: [
            "Im Herzen von Les Freres pulsiert die Begeisterung für einzigartigen Schmuck, der Geschichten erzählt und Persönlichkeit unterstreicht. Uns treibt die Idee an, dass jeder die Freiheit haben sollte, seine eigene Ästhetik zu erkunden und zu definieren. Aus diesem Grund haben wir eine Plattform geschaffen, die es Ihnen ermöglicht, Schmuckstücke zu gestalten, die so lebendig und vielseitig sind wie Ihr Leben selbst. Unsere Kollektionen sind mehr als nur Accessoires; sie sind Begleiter für jeden Tag und jede Gelegenheit, handgefertigt mit Liebe und Sorgfalt in Deutschland."
        ]),
        InfoSection(heading: "Unsere Vision", paragraphs: [
            "In einer schnelllebigen Welt fällt es vielen immer schwieriger, Individualität zu zeigen und sich visuell auszudrücken. Dabei sollte jeder die Möglichkeit haben, auch leicht von zuhause aus kreativ zu werden. Dies ist jedoch normalerweise mit allerlei Aufwand und nerviger Vorbereitung verbunden. Wir wollen dies ändern und unseren Kunden möglichst viel individuelle Entscheidungsfreiheit bieten. Somit sollen Kreativität und Mode besser zum Ausdruck gebracht werden. Im Laufe der Zeit ist das Ziel, ein immer größeres Sortiment aufzubauen. Dabei soll auch das Feedback der Kunden berücksichtigt werden; die Aufnahme neuer Perlen kann gerne über das Kontaktformular angeregt werden."
        ]),
        InfoSection(heading: "Unser Versprechen", paragraphs: [
            "Bei Les Freres steht die Freude am Selbstausdruck im Mittelpunkt. Wir setzen auf Nachhaltigkeit, Transparenz und eine enge Gemeinschaft von Schmuckbegeisterten. Unser Versprechen ist es, Ihnen nicht nur Schmuck, sondern ein Stück Lebensfreude zu liefern. Tauchen Sie ein in die Welt der Perlen und gestalten Sie mit uns Schmuck, der so einzigartig ist wie Ihr Fingerabdruck."
        ]),
        InfoSection(heading: nil, paragraphs: ["© 2024 Les Freres. Entdecken Sie mit uns die Kunst des Möglichen."])
    ])
}
