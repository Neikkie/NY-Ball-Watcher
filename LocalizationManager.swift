//
//  LocalizationManager.swift
//  NY Powerball
//
//  Created by Shanique Beckford on 3/10/26.
//

import SwiftUI
import Combine

class LocalizationManager: ObservableObject {
    @Published var currentLanguage: Language {
        didSet {
            UserDefaults.standard.set(currentLanguage.code, forKey: "selectedLanguage")
        }
    }
    
    @Published var drawingsDisplay: DrawingsDisplay {
        didSet {
            UserDefaults.standard.set(drawingsDisplay.rawValue, forKey: "drawingsDisplay")
        }
    }
    
    enum DrawingsDisplay: String, CaseIterable, Identifiable {
        case last3 = "last3"
        case lastMonth = "lastMonth"
        
        var id: String { rawValue }
    }
    
    enum Language: String, CaseIterable, Identifiable {
        case english = "English"
        case spanish = "Español"
        case french = "Français"
        case chinese = "中文"
        
        var id: String { rawValue }
        
        var code: String {
            switch self {
            case .english: return "en"
            case .spanish: return "es"
            case .french: return "fr"
            case .chinese: return "zh"
            }
        }
    }
    
    init() {
        let savedLanguageCode = UserDefaults.standard.string(forKey: "selectedLanguage") ?? "en"
        self.currentLanguage = Language.allCases.first { $0.code == savedLanguageCode } ?? .english
        
        let savedDisplay = UserDefaults.standard.string(forKey: "drawingsDisplay") ?? "last3"
        self.drawingsDisplay = DrawingsDisplay(rawValue: savedDisplay) ?? .last3
    }
    
    func translate(_ key: String) -> String {
        let translations = getTranslations()
        return translations[currentLanguage.code]?[key] ?? key
    }
    
    private func getTranslations() -> [String: [String: String]] {
        return [
            "en": [
                // Tab Items
                "tab.drawings": "Powerball",
                "tab.tickets": "My Tickets",
                "tab.achievements": "Achievements",
                "tab.statistics": "Statistics",
                "tab.settings": "Settings",
                
                // Drawings Screen
                "drawings.title": "NY Ball Watcher",
                "drawings.header": "Recent Powerball Drawings",
                "drawings.subtitle": "From NY.gov public data",
                "drawings.powerballLabel": "NEW YORK POWERBALL",
                "drawings.loading": "Loading drawings...",
                "drawings.error": "Unable to Load",
                "drawings.retry": "Try Again",
                "drawings.noData": "No Drawings Found",
                "drawings.checkBack": "Check back soon",
                "drawings.latest": "Latest Drawing",
                "drawings.date": "Drawing Date",
                "drawings.winningNumbers": "Winning Numbers",
                "drawings.powerPlay": "Power Play",
                "drawings.nextDrawing": "Next Drawing",
                "drawings.upcomingDrawings": "Upcoming Drawings",
                "drawings.today": "Today",
                "drawings.tomorrow": "Tomorrow",
                "drawings.in": "in",
                "drawings.days": "days",
                "drawings.day": "day",
                "drawings.latestDrawing": "Latest Powerball Drawing",
                "drawings.previousDrawings": "Previous Drawings",
                
                // Tickets Screen
                "tickets.title": "My Tickets",
                "tickets.noTickets": "No Tickets Yet",
                "tickets.addFirst": "Add your Powerball numbers\nto start tracking",
                "tickets.addButton": "Add Your First Ticket",
                "tickets.count": "ticket",
                "tickets.countPlural": "tickets",
                "tickets.saved": "saved",
                "tickets.matched": "You Matched!",
                "tickets.number": "number",
                "tickets.numbers": "numbers",
                "tickets.and": "and",
                "tickets.powerball": "Powerball",
                "tickets.added": "Added",
                "tickets.delete": "Delete",
                "tickets.edit": "Edit",
                
                // Add Ticket Screen
                "add.title": "Add Your Numbers",
                "add.subtitle": "Enter your Powerball ticket numbers",
                "add.quickPick": "Quick Pick - Random Numbers",
                "add.mainNumbers": "Main Numbers (1-69)",
                "add.powerballNumber": "Powerball Number (1-26)",
                "add.enterNumber": "Enter number",
                "add.enterPowerball": "Enter powerball",
                "add.button": "Add Ticket",
                "add.error": "Invalid Numbers",
                "add.errorMain": "Main number",
                "add.errorRange": "must be between 1 and 69",
                "add.errorUnique": "Main numbers must be unique",
                "add.errorPowerball": "Powerball number must be between 1 and 26",
                
                // Settings Screen
                "settings.title": "Settings",
                "settings.language": "Language",
                "settings.selectLanguage": "Select Language",
                "settings.notifications": "Notifications",
                "settings.enableNotifications": "Drawing Reminders",
                "settings.notificationsDesc": "Get notified before each drawing",
                "settings.reminderTime": "Remind me before drawing",
                "settings.15minutes": "15 min",
                "settings.30minutes": "30 min",
                "settings.1hour": "1 hour",
                "settings.2hours": "2 hours",
                "settings.about": "About",
                "settings.version": "Version",
                "settings.links": "Links",
                "settings.home": "Home",
                "settings.aboutLink": "About",
                "settings.privacyPolicy": "Privacy Policy",
                "settings.termsConditions": "Terms & Conditions",
                "settings.usage": "How to Use",
                "settings.disclaimer": "Legal Disclaimer",
                "settings.disclaimerText": "This app is not affiliated with or endorsed by the New York Lottery or Multi-State Lottery Association. All lottery data is sourced from publicly available information provided by the State of New York. This app is for informational purposes only. Users are responsible for verifying winning numbers with official lottery sources. No guarantee is made regarding the accuracy or timeliness of the information provided.",
                "settings.dataSource": "Data Source",
                "settings.display": "Display",
                "settings.drawingsToShow": "Drawings to Show",
                "settings.last3": "Last 3 Drawings",
                "settings.lastMonth": "Last Month",
                
                // Statistics Screen
                "stats.title": "Number Statistics",
                "stats.subtitle": "Historical frequency analysis",
                "stats.noData": "Not enough data for statistics",
                "stats.hotNumbers": "Hot Numbers",
                "stats.hotNumbersDesc": "Most frequently drawn numbers",
                "stats.coldNumbers": "Cold Numbers",
                "stats.coldNumbersDesc": "Least frequently drawn numbers",
                "stats.commonPowerball": "Most Common Powerballs",
                "stats.commonPowerballDesc": "Top 5 most drawn powerball numbers",
                "stats.commonMegaBall": "Most Common Mega Balls",
                "stats.commonMegaBallDesc": "Top 5 most drawn mega ball numbers",
                "stats.drawnTimes": "Drawn",
                "stats.viewAll": "View All",
                
                // Achievements
                "achievements.title": "Achievements",
                "achievements.subtitle": "Track your progress and unlock badges",
                "achievements.unlocked": "Unlocked",
                "achievements.ticketsAdded": "Tickets Added",
                "achievement.firstTicket": "First Steps",
                "achievement.firstTicketDesc": "Add your first ticket",
                "achievement.ticketCollector": "Collector",
                "achievement.ticketCollectorDesc": "Add 5 tickets",
                "achievement.ticketMaster": "Master",
                "achievement.ticketMasterDesc": "Add 10 tickets",
                "achievement.firstCheck": "First Check",
                "achievement.firstCheckDesc": "Check your first drawing",
                "achievement.regularChecker": "Regular",
                "achievement.regularCheckerDesc": "Check 10 drawings",
                "achievement.dedicated": "Dedicated",
                "achievement.dedicatedDesc": "Active for 7 days",
                "achievement.loyal": "Loyal Player",
                "achievement.loyalDesc": "Active for 30 days",
                
                // Share
                "share.drawingResults": "Powerball Drawing Results",
                "share.megaResults": "Mega Millions Drawing Results",
                "share.checkWith": "Check your numbers with",
                
                // Mega Millions
                "mega.title": "Mega Millions",
                "mega.header": "Recent Mega Millions Drawings",
                "mega.subtitle": "From NY.gov public data",
                "mega.label": "NEW YORK MEGA MILLIONS",
                "mega.winningNumbers": "Winning Numbers",
                "mega.megaBall": "Mega Ball",
                "mega.latestDrawing": "Latest Mega Millions Drawing",
                "mega.previousDrawings": "Previous Drawings",
                
                // Onboarding
                "onboarding.welcome": "Welcome to\nNY Ball Watcher",
                "onboarding.welcomeSubtitle": "Your personal Powerball tracking companion",
                "onboarding.swipe": "Swipe to continue",
                "onboarding.features": "What You Can Do",
                "onboarding.feature1Title": "View Latest Results",
                "onboarding.feature1Desc": "See the most recent Powerball drawings",
                "onboarding.feature2Title": "Track Your Tickets",
                "onboarding.feature2Desc": "Save and organize your numbers",
                "onboarding.feature3Title": "Multi-Language",
                "onboarding.feature3Desc": "Available in 4 languages",
                "onboarding.feature4Title": "Privacy First",
                "onboarding.feature4Desc": "Your data stays on your device",
                "onboarding.disclaimer": "Important Notice",
                "onboarding.understand": "I Understand & Continue",
                
                // Days of Week
                "day.monday": "Monday",
                "day.tuesday": "Tuesday",
                "day.wednesday": "Wednesday",
                "day.thursday": "Thursday",
                "day.friday": "Friday",
                "day.saturday": "Saturday",
                "day.sunday": "Sunday"
            ],
            "es": [
                // Tab Items
                "tab.drawings": "Sorteos",
                "tab.tickets": "Mis Boletos",
                "tab.achievements": "Logros",
                "tab.statistics": "Estadísticas",
                "tab.settings": "Ajustes",
                
                // Drawings Screen
                "drawings.title": "NY Ball Watcher",
                "drawings.header": "Sorteos Recientes de Powerball",
                "drawings.subtitle": "Datos públicos de NY.gov",
                "drawings.powerballLabel": "POWERBALL DE NUEVA YORK",
                "drawings.loading": "Cargando sorteos...",
                "drawings.error": "No se pudo cargar",
                "drawings.retry": "Intentar de nuevo",
                "drawings.noData": "No se encontraron sorteos",
                "drawings.checkBack": "Vuelve pronto",
                "drawings.latest": "Último Sorteo",
                "drawings.date": "Fecha del Sorteo",
                "drawings.winningNumbers": "Números Ganadores",
                "drawings.powerPlay": "Power Play",
                "drawings.nextDrawing": "Próximo Sorteo",
                "drawings.upcomingDrawings": "Próximos Sorteos",
                "drawings.today": "Hoy",
                "drawings.tomorrow": "Mañana",
                "drawings.in": "en",
                "drawings.days": "días",
                "drawings.day": "día",
                "drawings.latestDrawing": "Último Sorteo Powerball",
                "drawings.previousDrawings": "Sorteos Anteriores",
                
                // Tickets Screen
                "tickets.title": "Mis Boletos",
                "tickets.noTickets": "No hay boletos",
                "tickets.addFirst": "Agrega tus números de Powerball\npara comenzar a rastrear",
                "tickets.addButton": "Agregar tu primer boleto",
                "tickets.count": "boleto",
                "tickets.countPlural": "boletos",
                "tickets.saved": "guardados",
                "tickets.matched": "¡Coincidencia!",
                "tickets.number": "número",
                "tickets.numbers": "números",
                "tickets.and": "y",
                "tickets.powerball": "Powerball",
                "tickets.added": "Agregado",
                "tickets.delete": "Eliminar",
                "tickets.edit": "Editar",
                
                // Add Ticket Screen
                "add.title": "Agregar tus números",
                "add.subtitle": "Ingresa los números de tu boleto",
                "add.quickPick": "Selección Rápida - Números Aleatorios",
                "add.mainNumbers": "Números Principales (1-69)",
                "add.powerballNumber": "Número Powerball (1-26)",
                "add.enterNumber": "Ingresa número",
                "add.enterPowerball": "Ingresa powerball",
                "add.button": "Agregar Boleto",
                "add.error": "Números inválidos",
                "add.errorMain": "Número principal",
                "add.errorRange": "debe estar entre 1 y 69",
                "add.errorUnique": "Los números principales deben ser únicos",
                "add.errorPowerball": "El número Powerball debe estar entre 1 y 26",
                
                // Settings Screen
                "settings.title": "Ajustes",
                "settings.language": "Idioma",
                "settings.selectLanguage": "Seleccionar idioma",
                "settings.notifications": "Notificaciones",
                "settings.enableNotifications": "Recordatorios de Sorteos",
                "settings.notificationsDesc": "Recibe notificaciones antes de cada sorteo",
                "settings.reminderTime": "Recordarme antes del sorteo",
                "settings.15minutes": "15 min",
                "settings.30minutes": "30 min",
                "settings.1hour": "1 hora",
                "settings.2hours": "2 horas",
                "settings.about": "Acerca de",
                "settings.version": "Versión",
                "settings.links": "Enlaces",
                "settings.home": "Inicio",
                "settings.aboutLink": "Acerca de",
                "settings.privacyPolicy": "Política de Privacidad",
                "settings.termsConditions": "Términos y Condiciones",
                "settings.usage": "Cómo Usar",
                "settings.disclaimer": "Descargo de Responsabilidad Legal",
                "settings.disclaimerText": "Esta aplicación no está afiliada ni respaldada por la Lotería de Nueva York o la Asociación de Lotería Multiestatal. Todos los datos de lotería provienen de información pública proporcionada por el Estado de Nueva York. Esta aplicación es solo para fines informativos. Los usuarios son responsables de verificar los números ganadores con fuentes oficiales de lotería. No se garantiza la precisión o puntualidad de la información proporcionada.",
                "settings.dataSource": "Fuente de Datos",
                "settings.display": "Visualización",
                "settings.drawingsToShow": "Sorteos a Mostrar",
                "settings.last3": "Últimos 3 Sorteos",
                "settings.lastMonth": "Último Mes",
                
                // Statistics Screen
                "stats.title": "Estadísticas de Números",
                "stats.subtitle": "Análisis de frecuencia histórica",
                "stats.noData": "No hay suficientes datos para estadísticas",
                "stats.hotNumbers": "Números Calientes",
                "stats.hotNumbersDesc": "Números más frecuentemente sorteados",
                "stats.coldNumbers": "Números Fríos",
                "stats.coldNumbersDesc": "Números menos frecuentemente sorteados",
                "stats.commonPowerball": "Powerballs Más Comunes",
                "stats.commonPowerballDesc": "Top 5 números powerball más sorteados",
                "stats.commonMegaBall": "Mega Balls Más Comunes",
                "stats.commonMegaBallDesc": "Top 5 números mega ball más sorteados",
                "stats.drawnTimes": "Sorteado",
                "stats.viewAll": "Ver Todo",
                
                // Achievements
                "achievements.title": "Logros",
                "achievements.subtitle": "Sigue tu progreso y desbloquea insignias",
                "achievements.unlocked": "Desbloqueados",
                "achievements.ticketsAdded": "Boletos Agregados",
                "achievement.firstTicket": "Primeros Pasos",
                "achievement.firstTicketDesc": "Agrega tu primer boleto",
                "achievement.ticketCollector": "Coleccionista",
                "achievement.ticketCollectorDesc": "Agrega 5 boletos",
                "achievement.ticketMaster": "Maestro",
                "achievement.ticketMasterDesc": "Agrega 10 boletos",
                "achievement.firstCheck": "Primera Verificación",
                "achievement.firstCheckDesc": "Verifica tu primer sorteo",
                "achievement.regularChecker": "Regular",
                "achievement.regularCheckerDesc": "Verifica 10 sorteos",
                "achievement.dedicated": "Dedicado",
                "achievement.dedicatedDesc": "Activo durante 7 días",
                "achievement.loyal": "Jugador Leal",
                "achievement.loyalDesc": "Activo durante 30 días",
                
                // Share
                "share.drawingResults": "Resultados del Sorteo Powerball",
                "share.megaResults": "Resultados del Sorteo Mega Millions",
                "share.checkWith": "Verifica tus números con",
                
                // Mega Millions
                "mega.title": "Mega Millions",
                "mega.header": "Sorteos Recientes de Mega Millions",
                "mega.subtitle": "Datos públicos de NY.gov",
                "mega.label": "MEGA MILLIONS DE NUEVA YORK",
                "mega.winningNumbers": "Números Ganadores",
                "mega.megaBall": "Mega Bola",
                "mega.latestDrawing": "Último Sorteo Mega Millions",
                "mega.previousDrawings": "Sorteos Anteriores",
                
                // Onboarding
                "onboarding.welcome": "Bienvenido a\nNY Ball Watcher",
                "onboarding.welcomeSubtitle": "Tu compañero personal de seguimiento de Powerball",
                "onboarding.swipe": "Desliza para continuar",
                "onboarding.features": "Lo Que Puedes Hacer",
                "onboarding.feature1Title": "Ver Resultados Recientes",
                "onboarding.feature1Desc": "Consulta los últimos sorteos de Powerball",
                "onboarding.feature2Title": "Rastrea tus Boletos",
                "onboarding.feature2Desc": "Guarda y organiza tus números",
                "onboarding.feature3Title": "Multi-Idioma",
                "onboarding.feature3Desc": "Disponible en 4 idiomas",
                "onboarding.feature4Title": "Privacidad Primero",
                "onboarding.feature4Desc": "Tus datos permanecen en tu dispositivo",
                "onboarding.disclaimer": "Aviso Importante",
                "onboarding.understand": "Entiendo y Continuar",
                
                // Days of Week
                "day.monday": "Lunes",
                "day.tuesday": "Martes",
                "day.wednesday": "Miércoles",
                "day.thursday": "Jueves",
                "day.friday": "Viernes",
                "day.saturday": "Sábado",
                "day.sunday": "Domingo"
            ],
            "fr": [
                // Tab Items
                "tab.drawings": "Tirages",
                "tab.tickets": "Mes Billets",
                "tab.achievements": "Succès",
                "tab.statistics": "Statistiques",
                "tab.settings": "Paramètres",
                
                // Drawings Screen
                "drawings.title": "NY Ball Watcher",
                "drawings.header": "Tirages Récents Powerball",
                "drawings.subtitle": "Données publiques de NY.gov",
                "drawings.powerballLabel": "POWERBALL DE NEW YORK",
                "drawings.loading": "Chargement des tirages...",
                "drawings.error": "Impossible de charger",
                "drawings.retry": "Réessayer",
                "drawings.noData": "Aucun tirage trouvé",
                "drawings.checkBack": "Revenez bientôt",
                "drawings.latest": "Dernier Tirage",
                "drawings.date": "Date du Tirage",
                "drawings.winningNumbers": "Numéros Gagnants",
                "drawings.powerPlay": "Power Play",
                "drawings.nextDrawing": "Prochain Tirage",
                "drawings.upcomingDrawings": "Tirages à Venir",
                "drawings.today": "Aujourd'hui",
                "drawings.tomorrow": "Demain",
                "drawings.in": "dans",
                "drawings.days": "jours",
                "drawings.day": "jour",
                "drawings.latestDrawing": "Dernier Tirage Powerball",
                "drawings.previousDrawings": "Tirages Précédents",
                
                // Tickets Screen
                "tickets.title": "Mes Billets",
                "tickets.noTickets": "Aucun billet",
                "tickets.addFirst": "Ajoutez vos numéros Powerball\npour commencer le suivi",
                "tickets.addButton": "Ajouter votre premier billet",
                "tickets.count": "billet",
                "tickets.countPlural": "billets",
                "tickets.saved": "enregistrés",
                "tickets.matched": "Vous avez gagné!",
                "tickets.number": "numéro",
                "tickets.numbers": "numéros",
                "tickets.and": "et",
                "tickets.powerball": "Powerball",
                "tickets.added": "Ajouté",
                "tickets.delete": "Supprimer",
                "tickets.edit": "Modifier",
                
                // Add Ticket Screen
                "add.title": "Ajouter vos numéros",
                "add.subtitle": "Entrez les numéros de votre billet",
                "add.quickPick": "Sélection Rapide - Numéros Aléatoires",
                "add.mainNumbers": "Numéros Principaux (1-69)",
                "add.powerballNumber": "Numéro Powerball (1-26)",
                "add.enterNumber": "Entrez le numéro",
                "add.enterPowerball": "Entrez le powerball",
                "add.button": "Ajouter le billet",
                "add.error": "Numéros invalides",
                "add.errorMain": "Numéro principal",
                "add.errorRange": "doit être entre 1 et 69",
                "add.errorUnique": "Les numéros principaux doivent être uniques",
                "add.errorPowerball": "Le numéro Powerball doit être entre 1 et 26",
                
                // Settings Screen
                "settings.title": "Paramètres",
                "settings.language": "Langue",
                "settings.selectLanguage": "Sélectionner la langue",
                "settings.notifications": "Notifications",
                "settings.enableNotifications": "Rappels de Tirage",
                "settings.notificationsDesc": "Recevoir une notification avant chaque tirage",
                "settings.reminderTime": "Me rappeler avant le tirage",
                "settings.15minutes": "15 min",
                "settings.30minutes": "30 min",
                "settings.1hour": "1 heure",
                "settings.2hours": "2 heures",
                "settings.about": "À propos",
                "settings.version": "Version",
                "settings.links": "Liens",
                "settings.home": "Accueil",
                "settings.aboutLink": "À propos",
                "settings.privacyPolicy": "Politique de Confidentialité",
                "settings.termsConditions": "Termes et Conditions",
                "settings.usage": "Comment Utiliser",
                "settings.disclaimer": "Avertissement Légal",
                "settings.disclaimerText": "Cette application n'est pas affiliée ni approuvée par la Loterie de New York ou l'Association de Loterie Multi-États. Toutes les données de loterie proviennent d'informations publiques fournies par l'État de New York. Cette application est à titre informatif uniquement. Les utilisateurs sont responsables de vérifier les numéros gagnants auprès des sources officielles de loterie. Aucune garantie n'est donnée concernant l'exactitude ou la rapidité des informations fournies.",
                "settings.dataSource": "Source de Données",
                "settings.display": "Affichage",
                "settings.drawingsToShow": "Tirages à Afficher",
                "settings.last3": "3 Derniers Tirages",
                "settings.lastMonth": "Dernier Mois",
                
                // Statistics Screen
                "stats.title": "Statistiques des Numéros",
                "stats.subtitle": "Analyse de fréquence historique",
                "stats.noData": "Pas assez de données pour les statistiques",
                "stats.hotNumbers": "Numéros Chauds",
                "stats.hotNumbersDesc": "Numéros les plus fréquemment tirés",
                "stats.coldNumbers": "Numéros Froids",
                "stats.coldNumbersDesc": "Numéros les moins fréquemment tirés",
                "stats.commonPowerball": "Powerballs Les Plus Communs",
                "stats.commonPowerballDesc": "Top 5 numéros powerball les plus tirés",
                "stats.commonMegaBall": "Mega Balls Les Plus Communs",
                "stats.commonMegaBallDesc": "Top 5 numéros mega ball les plus tirés",
                "stats.drawnTimes": "Tiré",
                "stats.viewAll": "Voir Tout",
                
                // Achievements
                "achievements.title": "Succès",
                "achievements.subtitle": "Suivez vos progrès et débloquez des badges",
                "achievements.unlocked": "Débloqués",
                "achievements.ticketsAdded": "Billets Ajoutés",
                "achievement.firstTicket": "Premiers Pas",
                "achievement.firstTicketDesc": "Ajoutez votre premier billet",
                "achievement.ticketCollector": "Collectionneur",
                "achievement.ticketCollectorDesc": "Ajoutez 5 billets",
                "achievement.ticketMaster": "Maître",
                "achievement.ticketMasterDesc": "Ajoutez 10 billets",
                "achievement.firstCheck": "Première Vérification",
                "achievement.firstCheckDesc": "Vérifiez votre premier tirage",
                "achievement.regularChecker": "Régulier",
                "achievement.regularCheckerDesc": "Vérifiez 10 tirages",
                "achievement.dedicated": "Dévoué",
                "achievement.dedicatedDesc": "Actif pendant 7 jours",
                "achievement.loyal": "Joueur Fidèle",
                "achievement.loyalDesc": "Actif pendant 30 jours",
                
                // Share
                "share.drawingResults": "Résultats du Tirage Powerball",
                "share.megaResults": "Résultats du Tirage Mega Millions",
                "share.checkWith": "Vérifiez vos numéros avec",
                
                // Mega Millions
                "mega.title": "Mega Millions",
                "mega.header": "Tirages Récents Mega Millions",
                "mega.subtitle": "Données publiques de NY.gov",
                "mega.label": "MEGA MILLIONS DE NEW YORK",
                "mega.winningNumbers": "Numéros Gagnants",
                "mega.megaBall": "Méga Boule",
                "mega.latestDrawing": "Dernier Tirage Mega Millions",
                "mega.previousDrawings": "Tirages Précédents",
                
                // Onboarding
                "onboarding.welcome": "Bienvenue sur\nNY Ball Watcher",
                "onboarding.welcomeSubtitle": "Votre compagnon personnel de suivi Powerball",
                "onboarding.swipe": "Glissez pour continuer",
                "onboarding.features": "Ce Que Vous Pouvez Faire",
                "onboarding.feature1Title": "Voir les Résultats",
                "onboarding.feature1Desc": "Consultez les derniers tirages Powerball",
                "onboarding.feature2Title": "Suivez vos Billets",
                "onboarding.feature2Desc": "Enregistrez et organisez vos numéros",
                "onboarding.feature3Title": "Multi-Langue",
                "onboarding.feature3Desc": "Disponible en 4 langues",
                "onboarding.feature4Title": "Confidentialité d'abord",
                "onboarding.feature4Desc": "Vos données restent sur votre appareil",
                "onboarding.disclaimer": "Avis Important",
                "onboarding.understand": "Je Comprends et Continue",
                
                // Days of Week
                "day.monday": "Lundi",
                "day.tuesday": "Mardi",
                "day.wednesday": "Mercredi",
                "day.thursday": "Jeudi",
                "day.friday": "Vendredi",
                "day.saturday": "Samedi",
                "day.sunday": "Dimanche"
            ],
            "zh": [
                // Tab Items
                "tab.drawings": "开奖",
                "tab.tickets": "我的彩票",
                "tab.achievements": "成就",
                "tab.statistics": "统计",
                "tab.settings": "设置",
                
                // Drawings Screen
                "drawings.title": "纽约强力球",
                "drawings.header": "最近强力球开奖",
                "drawings.subtitle": "来自NY.gov公开数据",
                "drawings.powerballLabel": "纽约强力球",
                "drawings.loading": "加载中...",
                "drawings.error": "无法加载",
                "drawings.retry": "重试",
                "drawings.noData": "未找到开奖",
                "drawings.checkBack": "请稍后查看",
                "drawings.latest": "最新开奖",
                "drawings.date": "开奖日期",
                "drawings.winningNumbers": "中奖号码",
                "drawings.powerPlay": "倍率",
                "drawings.nextDrawing": "下次开奖",
                "drawings.upcomingDrawings": "即将开奖",
                "drawings.today": "今天",
                "drawings.tomorrow": "明天",
                "drawings.in": "",
                "drawings.days": "天后",
                "drawings.day": "天后",
                "drawings.latestDrawing": "最新强力球开奖",
                "drawings.previousDrawings": "之前的开奖",
                
                // Tickets Screen
                "tickets.title": "我的彩票",
                "tickets.noTickets": "暂无彩票",
                "tickets.addFirst": "添加您的强力球号码\n开始跟踪",
                "tickets.addButton": "添加第一张彩票",
                "tickets.count": "张彩票",
                "tickets.countPlural": "张彩票",
                "tickets.saved": "已保存",
                "tickets.matched": "中奖了！",
                "tickets.number": "个号码",
                "tickets.numbers": "个号码",
                "tickets.and": "和",
                "tickets.powerball": "强力球",
                "tickets.added": "添加于",
                "tickets.delete": "删除",
                "tickets.edit": "编辑",
                
                // Add Ticket Screen
                "add.title": "添加您的号码",
                "add.subtitle": "输入您的彩票号码",
                "add.quickPick": "快速选号 - 随机号码",
                "add.mainNumbers": "主号码 (1-69)",
                "add.powerballNumber": "强力球号码 (1-26)",
                "add.enterNumber": "输入号码",
                "add.enterPowerball": "输入强力球",
                "add.button": "添加彩票",
                "add.error": "无效号码",
                "add.errorMain": "主号码",
                "add.errorRange": "必须在1到69之间",
                "add.errorUnique": "主号码必须唯一",
                "add.errorPowerball": "强力球号码必须在1到26之间",
                
                // Settings Screen
                "settings.title": "设置",
                "settings.language": "语言",
                "settings.selectLanguage": "选择语言",
                "settings.notifications": "通知",
                "settings.enableNotifications": "开奖提醒",
                "settings.notificationsDesc": "在每次开奖前接收通知",
                "settings.reminderTime": "开奖前提醒我",
                "settings.15minutes": "15分钟",
                "settings.30minutes": "30分钟",
                "settings.1hour": "1小时",
                "settings.2hours": "2小时",
                "settings.about": "关于",
                "settings.version": "版本",
                "settings.links": "链接",
                "settings.home": "主页",
                "settings.aboutLink": "关于",
                "settings.privacyPolicy": "隐私政策",
                "settings.termsConditions": "条款和条件",
                "settings.usage": "使用方法",
                "settings.disclaimer": "法律免责声明",
                "settings.disclaimerText": "本应用程序与纽约彩票或多州彩票协会无关联或认可。所有彩票数据来源于纽约州提供的公开信息。本应用程序仅供参考。用户有责任通过官方彩票渠道验证中奖号码。对所提供信息的准确性或及时性不作任何保证。",
                "settings.dataSource": "数据来源",
                "settings.display": "显示",
                "settings.drawingsToShow": "显示开奖",
                "settings.last3": "最近3次",
                "settings.lastMonth": "最近一个月",
                
                // Statistics Screen
                "stats.title": "号码统计",
                "stats.subtitle": "历史频率分析",
                "stats.noData": "统计数据不足",
                "stats.hotNumbers": "热门号码",
                "stats.hotNumbersDesc": "最常开出的号码",
                "stats.coldNumbers": "冷门号码",
                "stats.coldNumbersDesc": "最少开出的号码",
                "stats.commonPowerball": "最常见强力球",
                "stats.commonPowerballDesc": "前5个最常开出的强力球号码",
                "stats.commonMegaBall": "最常见超级球",
                "stats.commonMegaBallDesc": "前5个最常开出的超级球号码",
                "stats.drawnTimes": "开出",
                "stats.viewAll": "查看全部",
                
                // Achievements
                "achievements.title": "成就",
                "achievements.subtitle": "追踪您的进度并解锁徽章",
                "achievements.unlocked": "已解锁",
                "achievements.ticketsAdded": "已添加彩票",
                "achievement.firstTicket": "初次尝试",
                "achievement.firstTicketDesc": "添加您的第一张彩票",
                "achievement.ticketCollector": "收藏家",
                "achievement.ticketCollectorDesc": "添加5张彩票",
                "achievement.ticketMaster": "大师",
                "achievement.ticketMasterDesc": "添加10张彩票",
                "achievement.firstCheck": "首次查看",
                "achievement.firstCheckDesc": "查看您的第一次开奖",
                "achievement.regularChecker": "常规用户",
                "achievement.regularCheckerDesc": "查看10次开奖",
                "achievement.dedicated": "专注玩家",
                "achievement.dedicatedDesc": "活跃7天",
                "achievement.loyal": "忠实玩家",
                "achievement.loyalDesc": "活跃30天",
                
                // Share
                "share.drawingResults": "强力球开奖结果",
                "share.megaResults": "超级百万开奖结果",
                "share.checkWith": "使用以下方式查看您的号码",
                
                // Mega Millions
                "mega.title": "超级百万",
                "mega.header": "最近超级百万开奖",
                "mega.subtitle": "来自NY.gov公开数据",
                "mega.label": "纽约超级百万",
                "mega.winningNumbers": "中奖号码",
                "mega.megaBall": "超级球",
                "mega.latestDrawing": "最新超级百万开奖",
                "mega.previousDrawings": "之前的开奖",
                
                // Onboarding
                "onboarding.welcome": "欢迎使用\nNY Ball Watcher",
                "onboarding.welcomeSubtitle": "您的个人强力球追踪伴侣",
                "onboarding.swipe": "滑动继续",
                "onboarding.features": "功能介绍",
                "onboarding.feature1Title": "查看最新结果",
                "onboarding.feature1Desc": "查看最近的强力球开奖",
                "onboarding.feature2Title": "追踪您的彩票",
                "onboarding.feature2Desc": "保存和整理您的号码",
                "onboarding.feature3Title": "多语言支持",
                "onboarding.feature3Desc": "支持4种语言",
                "onboarding.feature4Title": "隐私优先",
                "onboarding.feature4Desc": "您的数据保留在设备上",
                "onboarding.disclaimer": "重要提示",
                "onboarding.understand": "我理解并继续",
                
                // Days of Week
                "day.monday": "星期一",
                "day.tuesday": "星期二",
                "day.wednesday": "星期三",
                "day.thursday": "星期四",
                "day.friday": "星期五",
                "day.saturday": "星期六",
                "day.sunday": "星期日"
            ]
        ]
    }
}
