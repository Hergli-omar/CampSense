/// Chaînes françaises du module Transport (Trajets / covoiturage).
/// Libellés alignés sur la maquette Figma « Transport ».
class TransportStrings {
  TransportStrings._();

  // En-tête commun
  static const String breadcrumb = '04 / Trajets · GPS';

  // Rechercher un trajet
  static const String homeTitle = 'La route se partage';
  static const String searchFrom = 'Départ';
  static const String searchTo = 'Destination';
  static const String searchFromHint = 'Toutes villes';
  static const String searchToHint = 'Tous campings';
  static const String searchDate = 'Date du trajet';
  static const String searchAnyDate = 'Toutes les dates';
  static const String searchButton = 'Rechercher un covoiturage';
  static const String resultsOne = 'trajet pour votre sortie';
  static const String resultsMany = 'trajets pour votre sortie';
  static const String linkedTo = 'Lié au';
  static const String proposeTrip = 'Proposer un trajet';
  static const String placeLeft = 'place libre';
  static const String placesLeft = 'places libres';
  static const String placeWanted = 'place recherchée';
  static const String placesWanted = 'places recherchées';
  static const String full = 'Complet';
  static const String booked = 'Réservé';
  static const String request = 'Demande';
  static const String yourTrip = 'Vous';
  static const String emptyTitle = 'Aucun trajet trouvé';
  static const String emptyBody =
      'Modifiez votre recherche ou proposez une place dans votre voiture.';
  static const String clearSearch = 'Effacer';

  // Formulaire (créer / modifier)
  static const String createTitle = 'Proposer un trajet';
  static const String editTitle = 'Modifier le trajet';
  static const String driverChip = 'Conducteur';
  static const String requesterChip = 'Passager';
  static const String typeOffer = 'Je propose';
  static const String typeRequest = 'Je cherche';
  static const String fromLabel = 'Point de départ';
  static const String meetingLabel = 'Point de rendez-vous';
  static const String meetingHint = 'Ex : gare, parvis sud';
  static const String toLabel = 'Destination camping';
  static const String dateLabel = 'Date';
  static const String timeLabel = 'Départ';
  static const String seatsLabel = 'Places proposées';
  static const String seatsWantedLabel = 'Places recherchées';
  static const String priceLabel = 'Participation';
  static const String perPerson = '/ personne';
  static const String outingLabel = 'Sortie associée';
  static const String outingHint = 'Ex : Bivouac de Aïn Draham';
  static const String infoLabel = 'Informations utiles';
  static const String infoHint = 'Place pour les sacs et les tentes…';
  static const String chooseCity = 'Choisir une ville';
  static const String chooseCamp = 'Choisir un camping';
  static const String useMyPosition = 'Ma position GPS';
  static const String gpsNoteTitle = 'Position GPS, avec votre accord';
  static const String gpsNoteBody =
      'Le suivi de position ne démarre que pendant le trajet et peut être arrêté.';
  static const String changesTitle = 'Horaire et places modifiés';
  static const String noChangesTitle = 'Aucune modification pour l’instant';
  static const String passengersInformed = 'seront informé·es après enregistrement.';
  static const String noPassengersYet = 'Aucun passager n’a encore réservé.';
  static const String publish = 'Publier le trajet';
  static const String cancelCreate = 'Annuler la création';
  static const String saveEdit = 'Enregistrer le trajet';
  static const String cancelEdit = 'Abandonner les modifications';
  static const String created = 'Trajet publié';
  static const String updated = 'Trajet mis à jour';
  static const String errorChoosePlace = 'Choisissez un lieu';
  static const String errorSamePlace = 'Le départ et la destination doivent être différents.';
  static const String errorPast = 'Choisissez une date à venir.';
  static const String errorSeats = 'Entre 1 et 8';
  static const String errorPrice = 'Montant invalide';
  static const String gpsUnavailable = 'Activez la localisation pour utiliser le GPS.';

  // Détail + suppression
  static const String driverRole = 'conducteur';
  static const String requesterRole = 'passager';
  static const String yourProposal = 'Votre proposition';
  static const String seatsBooked = 'places réservées';
  static const String passengersPrefix = 'Passagers :';
  static const String noPassengers = 'Aucun passager pour l’instant.';
  static const String and = 'et';
  static const String meetingAt = 'Rendez-vous';
  static const String startTracking = 'Démarrer le suivi GPS';
  static const String openTracking = 'Voir le suivi GPS';
  static const String followDriver = 'Suivre le conducteur';
  static const String edit = 'Modifier';
  static const String delete = 'Supprimer';
  static const String reserve = 'Réserver une place';
  static const String offerRide = 'Proposer mon véhicule';
  static const String cancelReservation = 'Annuler ma réservation';
  static const String howManySeats = 'Combien de places ?';
  static const String reservationDone = 'Réservation confirmée';
  static const String reservationCancelled = 'Réservation annulée';
  static const String deleteTitle = 'Supprimer ce trajet ?';
  static const String deleteConfirm = 'Supprimer le trajet';
  static const String deleteKeep = 'Non, conserver';
  static const String deleteOutingKept = 'La sortie camping n’est pas annulée.';
  static const String deleteLoseBooking = 'perdront leur réservation et seront informé·es.';
  static const String deleted = 'Trajet supprimé';
  static const String cancelResTitle = 'Annuler votre réservation ?';
  static const String cancelResBody = 'Votre place sera libérée pour un autre campeur.';
  static const String back = 'Retour';
  static const String tripNotFound = 'Trajet introuvable.';

  // Suivi cartographique
  static const String trackingTitle = 'En route vers le camp';
  static const String trackingChip = 'Suivi GPS · en direct';
  static const String distanceTo = 'Distance jusqu’à';
  static const String arrivalIn = 'arrivée dans';
  static const String lastApproach = 'Dernière approche';
  static const String onTheWay = 'En route';
  static const String followRoad = 'Suivre la route vers le camping';
  static const String precision = 'précision ±';
  static const String updatedAt = 'Mise à jour à';
  static const String waitingSignal = 'En attente du signal GPS…';
  static const String driverNotSharing = 'Le conducteur ne partage pas encore sa position.';
  static const String eyesTitle = 'Gardez les yeux sur la route';
  static const String eyesBody =
      'Consultez la carte à l’arrêt ou confiez le téléphone à un passager.';
  static const String stopTracking = 'Arrêter le suivi GPS';
  static const String close = 'Fermer le suivi';
  static const String trackingStopped = 'Suivi GPS arrêté';

  // Erreurs
  static const String errorNotLoggedIn = 'Connectez-vous pour gérer vos trajets.';
  static const String errorNotOwner = 'Vous ne pouvez modifier que vos propres trajets.';
  static const String errorNotEnoughSeats = 'Pas assez de places disponibles.';

  // Unités
  static const String currency = 'DT';
  static const String free = 'Gratuit';
  static const String km = 'km';
  static const String min = 'min';
}
