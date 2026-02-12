import 'dart:math';
import '../models/player.dart';
import '../models/club.dart';

class GameData {
  final Random _random = Random(42); // Fixed seed for reproducibility

  List<Club> generateClubs() {
    return _clubDefinitions.map((d) => Club(
      id: d['id'] as String,
      name: d['name'] as String,
      country: d['country'] as String,
      continent: d['continent'] as String,
      league: d['league'] as String,
      reputation: d['reputation'] as int,
      budget: (d['budget'] as num).toDouble(),
    )).toList();
  }

  List<Player> generatePlayers() {
    final players = <Player>[];
    int playerId = 1;

    for (final clubDef in _clubDefinitions) {
      final clubId = clubDef['id'] as String;
      final country = clubDef['country'] as String;
      final reputation = clubDef['reputation'] as int;
      final names = _getNamesForCountry(country);

      // Squad composition
      final positions = [
        Position.GK, Position.GK, Position.GK,
        Position.CB, Position.CB, Position.CB, Position.CB, Position.CB,
        Position.LB, Position.LB,
        Position.RB, Position.RB,
        Position.CDM, Position.CDM,
        Position.CM, Position.CM, Position.CM,
        Position.CAM, Position.CAM,
        Position.LW, Position.LW,
        Position.RW, Position.RW,
        Position.ST, Position.ST,
      ];

      for (int i = 0; i < 25; i++) {
        final name = names[_random.nextInt(names.length)];
        final surname = _getSurnamesForCountry(country)[_random.nextInt(_getSurnamesForCountry(country).length)];
        final pos = positions[i];
        final age = 17 + _random.nextInt(7); // 17-23
        final baseSkill = (reputation * 0.6 + _random.nextInt(25)).clamp(30, 85).toInt();
        final skills = _generateSkills(pos, baseSkill);
        final potential = (baseSkill + 10 + _random.nextInt(15)).clamp(60, 99);
        final marketValue = _calculateMarketValue(skills, potential, age);

        players.add(Player(
          id: 'player_$playerId',
          name: '$name $surname',
          age: age,
          nationality: country,
          clubId: clubId,
          position: pos,
          skills: skills,
          marketValue: marketValue,
          potential: potential,
          motivation: 50 + _random.nextInt(40),
        ));
        playerId++;
      }
    }
    return players;
  }

  PlayerSkills _generateSkills(Position pos, int base) {
    int v(int mod) => (base + mod + _random.nextInt(15) - 7).clamp(30, 95);

    switch (pos) {
      case Position.GK:
        return PlayerSkills(
          pace: v(-15), shooting: v(-25), passing: v(-10), dribbling: v(-20),
          defending: v(5), physical: v(0), goalkeeping: v(20),
          vision: v(-5), crossing: v(-20), heading: v(-10),
          stamina: v(0), aggression: v(-5), composure: v(10),
          positioning: v(10), freeKick: v(-20),
        );
      case Position.CB:
        return PlayerSkills(
          pace: v(-5), shooting: v(-10), passing: v(-5), dribbling: v(-10),
          defending: v(15), physical: v(10), goalkeeping: v(-30),
          vision: v(-5), crossing: v(-15), heading: v(15),
          stamina: v(5), aggression: v(10), composure: v(5),
          positioning: v(10), freeKick: v(-15),
        );
      case Position.LB:
      case Position.RB:
        return PlayerSkills(
          pace: v(10), shooting: v(-10), passing: v(5), dribbling: v(5),
          defending: v(10), physical: v(5), goalkeeping: v(-30),
          vision: v(0), crossing: v(15), heading: v(-5),
          stamina: v(10), aggression: v(5), composure: v(0),
          positioning: v(5), freeKick: v(-10),
        );
      case Position.CDM:
        return PlayerSkills(
          pace: v(-5), shooting: v(-5), passing: v(10), dribbling: v(0),
          defending: v(15), physical: v(10), goalkeeping: v(-30),
          vision: v(5), crossing: v(-5), heading: v(5),
          stamina: v(10), aggression: v(10), composure: v(5),
          positioning: v(10), freeKick: v(-5),
        );
      case Position.CM:
        return PlayerSkills(
          pace: v(0), shooting: v(5), passing: v(15), dribbling: v(5),
          defending: v(5), physical: v(5), goalkeeping: v(-30),
          vision: v(15), crossing: v(5), heading: v(0),
          stamina: v(10), aggression: v(0), composure: v(5),
          positioning: v(5), freeKick: v(5),
        );
      case Position.CAM:
        return PlayerSkills(
          pace: v(5), shooting: v(10), passing: v(15), dribbling: v(15),
          defending: v(-10), physical: v(-5), goalkeeping: v(-30),
          vision: v(20), crossing: v(5), heading: v(-5),
          stamina: v(0), aggression: v(-5), composure: v(10),
          positioning: v(5), freeKick: v(15),
        );
      case Position.LW:
      case Position.RW:
        return PlayerSkills(
          pace: v(15), shooting: v(10), passing: v(5), dribbling: v(15),
          defending: v(-15), physical: v(-5), goalkeeping: v(-30),
          vision: v(5), crossing: v(15), heading: v(-10),
          stamina: v(5), aggression: v(-5), composure: v(0),
          positioning: v(0), freeKick: v(5),
        );
      case Position.ST:
      case Position.CF:
        return PlayerSkills(
          pace: v(10), shooting: v(20), passing: v(0), dribbling: v(10),
          defending: v(-20), physical: v(10), goalkeeping: v(-30),
          vision: v(5), crossing: v(-10), heading: v(15),
          stamina: v(5), aggression: v(10), composure: v(10),
          positioning: v(15), freeKick: v(5),
        );
    }
  }

  double _calculateMarketValue(PlayerSkills skills, int potential, int age) {
    double base = skills.overall * 50000.0;
    base *= (1 + (potential - 60) / 40);
    if (age <= 19) base *= 1.3;
    else if (age <= 21) base *= 1.1;
    base += _random.nextInt(500000);
    return (base / 100000).round() * 100000.0;
  }

  List<String> _getNamesForCountry(String country) {
    final map = {
      'Spain': ['Alejandro', 'Pablo', 'Carlos', 'Diego', 'Miguel', 'Sergio', 'Alvaro', 'Iker', 'Hugo', 'Adrian', 'Marco', 'Raul', 'Javier', 'Andres', 'Lucas'],
      'England': ['James', 'Oliver', 'Harry', 'George', 'Charlie', 'Jack', 'Thomas', 'Noah', 'William', 'Ethan', 'Mason', 'Logan', 'Daniel', 'Ryan', 'Callum'],
      'Germany': ['Lukas', 'Jonas', 'Leon', 'Finn', 'Noah', 'Paul', 'Felix', 'Elias', 'Max', 'Tim', 'Jan', 'Niklas', 'Moritz', 'David', 'Luca'],
      'Italy': ['Marco', 'Luca', 'Alessandro', 'Matteo', 'Lorenzo', 'Andrea', 'Gabriele', 'Riccardo', 'Federico', 'Tommaso', 'Pietro', 'Nicolo', 'Filippo', 'Simone', 'Davide'],
      'France': ['Antoine', 'Lucas', 'Hugo', 'Louis', 'Mathis', 'Nathan', 'Theo', 'Enzo', 'Jules', 'Raphael', 'Clement', 'Maxime', 'Adrien', 'Baptiste', 'Etienne'],
      'Netherlands': ['Daan', 'Lars', 'Thijs', 'Luuk', 'Jesse', 'Bram', 'Sven', 'Ruben', 'Stijn', 'Bas', 'Joost', 'Wouter', 'Mees', 'Tijn', 'Jayden'],
      'Portugal': ['Diogo', 'Tiago', 'Bernardo', 'Goncalo', 'Rui', 'Joao', 'Pedro', 'Andre', 'Bruno', 'Rafael', 'Vasco', 'Nuno', 'Miguel', 'Francisco', 'Henrique'],
      'Scotland': ['Callum', 'Liam', 'Finlay', 'Lewis', 'Ross', 'Aiden', 'Craig', 'Ewan', 'Hamish', 'Fraser', 'Blair', 'Gregor', 'Duncan', 'Angus', 'Murray'],
      'Turkey': ['Emre', 'Burak', 'Arda', 'Kerem', 'Yusuf', 'Mehmet', 'Mert', 'Enes', 'Baris', 'Caner', 'Oguz', 'Tolga', 'Alper', 'Eren', 'Hakan'],
      'Austria': ['Lukas', 'Felix', 'David', 'Maximilian', 'Jakob', 'Tobias', 'Stefan', 'Patrick', 'Michael', 'Florian', 'Sebastian', 'Christoph', 'Marcel', 'Thomas', 'Simon'],
      'Croatia': ['Luka', 'Ivan', 'Marko', 'Ante', 'Josip', 'Mateo', 'Nikola', 'Petar', 'Dario', 'Filip', 'Lovro', 'Domagoj', 'Mislav', 'Karlo', 'Tin'],
      'Ukraine': ['Oleksandr', 'Andriy', 'Viktor', 'Dmytro', 'Serhiy', 'Mykola', 'Bohdan', 'Taras', 'Artem', 'Vladyslav', 'Denys', 'Ihor', 'Oleg', 'Ruslan', 'Vitaliy'],
      'Russia': ['Ivan', 'Dmitri', 'Alexei', 'Mikhail', 'Nikita', 'Sergei', 'Andrei', 'Viktor', 'Roman', 'Pavel', 'Artem', 'Denis', 'Kirill', 'Maxim', 'Daniil'],
      'Greece': ['Nikos', 'Giorgos', 'Dimitris', 'Kostas', 'Yannis', 'Christos', 'Panagiotis', 'Stelios', 'Alexandros', 'Michalis', 'Spyros', 'Vasilis', 'Thanasis', 'Stavros', 'Evangelos'],
      'Denmark': ['Mikkel', 'Christian', 'Rasmus', 'Frederik', 'Oliver', 'Kasper', 'Mathias', 'Simon', 'Andreas', 'Mads', 'Emil', 'Jonas', 'Nikolaj', 'Viktor', 'Magnus'],
      'Sweden': ['Erik', 'Oscar', 'Viktor', 'Hugo', 'Alexander', 'Linus', 'Emil', 'Lucas', 'Isak', 'Elias', 'Gustav', 'Axel', 'Ludwig', 'Sebastian', 'Albin'],
      'Belgium': ['Thibaut', 'Kevin', 'Eden', 'Romelu', 'Dries', 'Youri', 'Leander', 'Thorgan', 'Michy', 'Yannick', 'Axel', 'Dennis', 'Timothy', 'Hans', 'Nacer'],
      'Switzerland': ['Xherdan', 'Granit', 'Fabian', 'Haris', 'Denis', 'Kevin', 'Manuel', 'Remo', 'Breel', 'Noah', 'Nico', 'Djibril', 'Renato', 'Silvan', 'Cedric'],
      'Argentina': ['Santiago', 'Mateo', 'Thiago', 'Lautaro', 'Facundo', 'Nicolas', 'Gonzalo', 'Joaquin', 'Julian', 'Alejandro', 'Enzo', 'Lionel', 'Mauro', 'Angel', 'Rodrigo'],
      'Brazil': ['Lucas', 'Gabriel', 'Matheus', 'Pedro', 'Vinicius', 'Joao', 'Rafael', 'Arthur', 'Caio', 'Felipe', 'Erick', 'Gustavo', 'Henrique', 'Danilo', 'Wesley'],
      'Uruguay': ['Federico', 'Rodrigo', 'Sebastian', 'Nicolas', 'Martin', 'Giorgian', 'Facundo', 'Manuel', 'Agustin', 'Diego', 'Luis', 'Edinson', 'Ronald', 'Maximiliano', 'Jose'],
      'Chile': ['Alexis', 'Arturo', 'Eduardo', 'Mauricio', 'Francisco', 'Ignacio', 'Felipe', 'Cristian', 'Marcelo', 'Nicolas', 'Gonzalo', 'Sebastian', 'Pablo', 'Diego', 'Matias'],
      'Peru': ['Paolo', 'Edison', 'Jefferson', 'Andre', 'Christian', 'Renato', 'Alexander', 'Rodrigo', 'Miguel', 'Sergio', 'Luis', 'Carlos', 'Diego', 'Gabriel', 'Pedro'],
      'Colombia': ['James', 'Juan', 'Luis', 'Radamel', 'David', 'Santiago', 'Yerry', 'Carlos', 'Johan', 'Fredy', 'Duvan', 'Sebastian', 'Miguel', 'Mateus', 'Andres'],
      'Paraguay': ['Oscar', 'Miguel', 'Angel', 'Gustavo', 'Derlis', 'Antonio', 'Bruno', 'Rodrigo', 'Julio', 'Carlos', 'Fernando', 'Fabian', 'Cristian', 'Jorge', 'Roberto'],
      'Ecuador': ['Enner', 'Antonio', 'Angel', 'Moises', 'Pervis', 'Robert', 'Carlos', 'Jhon', 'Michael', 'Byron', 'Christian', 'Alexander', 'Gonzalo', 'Luis', 'Jeremy'],
      'Bolivia': ['Marcelo', 'Juan', 'Carlos', 'Alejandro', 'Diego', 'Jhasmani', 'Samuel', 'Gilbert', 'Ramiro', 'Victor', 'Leonardo', 'Henry', 'Boris', 'Ronald', 'Fernando'],
      'Egypt': ['Mohamed', 'Ahmed', 'Omar', 'Ali', 'Hassan', 'Mahmoud', 'Ibrahim', 'Mostafa', 'Youssef', 'Amr', 'Karim', 'Trezeguet', 'Marwan', 'Tarek', 'Walid'],
      'Morocco': ['Achraf', 'Youssef', 'Hakim', 'Noussair', 'Sofiane', 'Amine', 'Aziz', 'Nayef', 'Romain', 'Jawad', 'Mehdi', 'Sofyan', 'Selim', 'Munir', 'Zakaria'],
      'Tunisia': ['Wahbi', 'Youssef', 'Ellyes', 'Anis', 'Hannibal', 'Ferjani', 'Ali', 'Mohamed', 'Hamza', 'Bassem', 'Issam', 'Ghaylen', 'Yoann', 'Naim', 'Seifeddine'],
      'South Africa': ['Percy', 'Themba', 'Bongani', 'Keagan', 'Lyle', 'Dean', 'Thulani', 'Sipho', 'Khama', 'Itumeleng', 'Andile', 'Sibusiso', 'Siyanda', 'Luke', 'Ronwen'],
      'DR Congo': ['Cedric', 'Yannick', 'Chancel', 'Dieumerci', 'Tresor', 'Arthur', 'Mechak', 'Gael', 'Merveille', 'Elia', 'Nathan', 'Ben', 'Fiston', 'Jackson', 'Paul'],
      'Tanzania': ['Mbwana', 'Erasto', 'Thomas', 'John', 'Simon', 'Himid', 'Farid', 'Mudathir', 'Salum', 'Ibrahim', 'Kelvin', 'David', 'Joseph', 'Frank', 'Emmanuel'],
      'Nigeria': ['Victor', 'Kelechi', 'Wilfred', 'Samuel', 'Alex', 'Ahmed', 'Kenneth', 'Moses', 'Odion', 'Emmanuel', 'Taiwo', 'Peter', 'John', 'Henry', 'Paul'],
      'Ghana': ['Thomas', 'Jordan', 'Kamaldeen', 'Mohammed', 'Daniel', 'Joseph', 'Jonathan', 'Jeffrey', 'Abdul', 'Baba', 'Harrison', 'Samuel', 'Yaw', 'Kwame', 'Ernest'],
      'Guinea': ['Naby', 'Amadou', 'Ibrahima', 'Sekou', 'Mady', 'Mohamed', 'Issiaga', 'Florentin', 'Saidouba', 'Oumar', 'Alpha', 'Mamadou', 'Alhassane', 'Abdoulaye', 'Kamil'],
      'Angola': ['Gelson', 'Wilson', 'Djalma', 'Bastos', 'Manuel', 'Helder', 'Geraldo', 'Eduardo', 'Ricardo', 'Mateus', 'Fredy', 'Mabululu', 'Joaquim', 'Zini', 'Fabrice'],
      'Saudi Arabia': ['Salem', 'Fahad', 'Yasser', 'Salman', 'Abdullah', 'Nawaf', 'Saud', 'Firas', 'Hattan', 'Mohammed', 'Ali', 'Turki', 'Khalid', 'Hamad', 'Abdulrahman'],
      'Iran': ['Mehdi', 'Alireza', 'Sardar', 'Karim', 'Vahid', 'Ehsan', 'Reza', 'Omid', 'Saman', 'Milad', 'Ahmad', 'Ali', 'Hossein', 'Mohammad', 'Amir'],
      'South Korea': ['Heung-min', 'Jae-sung', 'Min-jae', 'Hwang', 'Woo-yeong', 'Gue-sung', 'In-beom', 'Seung-ho', 'Jin-su', 'Dong-jun', 'Sang-ho', 'Tae-hwan', 'Ji-sung', 'Young-gwon', 'Chan-hee'],
      'Japan': ['Takefusa', 'Kaoru', 'Daichi', 'Junya', 'Ritsu', 'Takuma', 'Wataru', 'Ao', 'Hidemasa', 'Keito', 'Yuki', 'Koji', 'Hiroki', 'Shuto', 'Reo'],
      'China': ['Wu', 'Zhang', 'Wei', 'Lei', 'Hao', 'Yan', 'Lin', 'Chen', 'Peng', 'Gao', 'Li', 'Xie', 'Tan', 'Luo', 'Feng'],
      'India': ['Sunil', 'Sandesh', 'Gurpreet', 'Anirudh', 'Brandon', 'Ashique', 'Lallianzuala', 'Manvir', 'Udanta', 'Sahal', 'Akash', 'Liston', 'Narender', 'Pritam', 'Rahul'],
      'Thailand': ['Chanathip', 'Teerasil', 'Theerathon', 'Supachok', 'Ekanit', 'Sarach', 'Bordin', 'Philip', 'Worawut', 'Tanaboon', 'Adisak', 'Pansa', 'Korrakot', 'Nattawut', 'Sumanya'],
      'Malaysia': ['Safawi', 'Syafiq', 'Akhyar', 'Shahrul', 'Dion', 'Mohamadou', 'Arif', 'Farizal', 'La\'Vere', 'Brendan', 'Matthew', 'Junior', 'Faisal', 'Irfan', 'Nazmi'],
      'Qatar': ['Akram', 'Almoez', 'Hassan', 'Bassam', 'Tarek', 'Abdulaziz', 'Karim', 'Boualem', 'Pedro', 'Rodrigo', 'Ahmad', 'Homam', 'Salem', 'Ismaeel', 'Mohammed'],
      'UAE': ['Ali', 'Omar', 'Khalfan', 'Fabio', 'Caio', 'Harib', 'Sultan', 'Walid', 'Bandar', 'Majed', 'Khalid', 'Ahmad', 'Abdulla', 'Hamdan', 'Ismail'],
      'Uzbekistan': ['Eldor', 'Jaloliddin', 'Oston', 'Islom', 'Abbosbek', 'Husniddin', 'Dostonbek', 'Jasurbek', 'Bobir', 'Ulugbek', 'Otabek', 'Sherzod', 'Sardor', 'Jamshid', 'Aziz'],
      'Mexico': ['Hirving', 'Raul', 'Edson', 'Guillermo', 'Jesus', 'Hector', 'Andres', 'Diego', 'Cesar', 'Orbelin', 'Alexis', 'Roberto', 'Gerardo', 'Jorge', 'Santiago'],
      'Costa Rica': ['Keylor', 'Bryan', 'Celso', 'Joel', 'Oscar', 'Johan', 'Kendall', 'Francisco', 'Jewison', 'Brandon', 'Youstin', 'Anthony', 'Gerson', 'Alonso', 'Manfred'],
      'Guatemala': ['Carlos', 'Jose', 'Marco', 'Darwin', 'Nicholas', 'Oscar', 'Rodrigo', 'Alejandro', 'Gerardo', 'Moises', 'Stheven', 'Robin', 'Luis', 'Jorge', 'Kevin'],
      'Honduras': ['Alberth', 'Romell', 'Anthony', 'Maynor', 'Andy', 'Kervin', 'Edwin', 'Bryan', 'Jonathan', 'Jerry', 'Carlos', 'Luis', 'Diego', 'Emilio', 'Kevin'],
      'El Salvador': ['Alexander', 'Darwin', 'Eriq', 'Joshua', 'Bryan', 'Enrico', 'Ronald', 'Jairo', 'Narciso', 'Kevin', 'Marvin', 'Oscar', 'Nelson', 'Gerson', 'Dustin'],
      'New Zealand': ['Chris', 'Winston', 'Ryan', 'Tommy', 'Joe', 'Liberato', 'Marco', 'Callum', 'Matthew', 'Ben', 'Michael', 'Kosta', 'Alex', 'Elijah', 'Oliver'],
      'New Caledonia': ['Jean-Philippe', 'Bertrand', 'Georges', 'Rocky', 'Cedric', 'Emile', 'Jacques', 'Pierre', 'Antoine', 'Rene', 'Claude', 'Marcel', 'Alain', 'Henri', 'Francois'],
    };
    return map[country] ?? ['Alex', 'Max', 'Leo', 'Sam', 'Ben', 'Tom', 'Jack', 'Ryan', 'Luke', 'Adam', 'Dan', 'Chris', 'Mike', 'Nick', 'Joe'];
  }

  List<String> _getSurnamesForCountry(String country) {
    final map = {
      'Spain': ['Garcia', 'Martinez', 'Lopez', 'Rodriguez', 'Fernandez', 'Gonzalez', 'Sanchez', 'Hernandez', 'Torres', 'Ruiz', 'Moreno', 'Diaz', 'Alvarez', 'Romero', 'Navarro'],
      'England': ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Wilson', 'Taylor', 'Davies', 'Evans', 'Walker', 'Wright', 'Robinson', 'Thompson', 'Hall', 'Green'],
      'Germany': ['Muller', 'Schmidt', 'Weber', 'Wagner', 'Fischer', 'Becker', 'Hoffmann', 'Schultze', 'Koch', 'Richter', 'Klein', 'Wolf', 'Neumann', 'Schwarz', 'Braun'],
      'Italy': ['Rossi', 'Bianchi', 'Romano', 'Colombo', 'Ricci', 'Marino', 'Greco', 'Bruno', 'Gallo', 'Conti', 'Costa', 'Mancini', 'Longo', 'Serra', 'Ferrara'],
      'France': ['Martin', 'Bernard', 'Dubois', 'Thomas', 'Robert', 'Richard', 'Petit', 'Durand', 'Leroy', 'Moreau', 'Simon', 'Laurent', 'Lefebvre', 'Michel', 'Garcia'],
      'Netherlands': ['de Jong', 'van Dijk', 'Bakker', 'Visser', 'de Boer', 'Smit', 'Meijer', 'de Groot', 'Bos', 'Peters', 'Hendriks', 'van Leeuwen', 'Dekker', 'Brouwer', 'de Wit'],
      'Portugal': ['Silva', 'Santos', 'Ferreira', 'Pereira', 'Oliveira', 'Costa', 'Rodrigues', 'Martins', 'Fernandes', 'Goncalves', 'Lopes', 'Marques', 'Almeida', 'Ribeiro', 'Pinto'],
      'Scotland': ['McGregor', 'Campbell', 'Stewart', 'Robertson', 'Murray', 'Fraser', 'MacDonald', 'Wilson', 'Anderson', 'Thomson', 'Reid', 'Scott', 'Hamilton', 'Graham', 'Morrison'],
      'Turkey': ['Yilmaz', 'Demir', 'Kaya', 'Celik', 'Sahin', 'Ozturk', 'Arslan', 'Dogan', 'Kilic', 'Aslan', 'Aydin', 'Ozdemir', 'Yildiz', 'Polat', 'Koc'],
      'Austria': ['Gruber', 'Huber', 'Bauer', 'Wagner', 'Steiner', 'Berger', 'Moser', 'Mayer', 'Hofer', 'Leitner', 'Pichler', 'Eder', 'Fischer', 'Schuster', 'Winkler'],
      'Croatia': ['Modric', 'Perisic', 'Kovacic', 'Brozovic', 'Kramaric', 'Vlasic', 'Livaja', 'Juranovic', 'Gvardiol', 'Sucic', 'Pasalic', 'Orsic', 'Majer', 'Budimir', 'Ivanusec'],
      'Ukraine': ['Shevchenko', 'Kovalenko', 'Bondarenko', 'Tkachenko', 'Lysenko', 'Melnyk', 'Marchenko', 'Kravchenko', 'Sydorenko', 'Boyko', 'Moroz', 'Savchenko', 'Rudenko', 'Ponomarenko', 'Polishchuk'],
      'Russia': ['Ivanov', 'Petrov', 'Sidorov', 'Smirnov', 'Kuznetsov', 'Popov', 'Sokolov', 'Lebedev', 'Kozlov', 'Novikov', 'Morozov', 'Volkov', 'Alekseev', 'Vasilev', 'Fedorov'],
      'Greece': ['Papadopoulos', 'Nikolaou', 'Georgiou', 'Dimitriou', 'Konstantinou', 'Christodoulou', 'Ioannou', 'Petrou', 'Vasileiou', 'Antoniou', 'Karagiannis', 'Panagiotou', 'Stavrou', 'Andreou', 'Alexiou'],
      'Denmark': ['Nielsen', 'Jensen', 'Hansen', 'Pedersen', 'Andersen', 'Christensen', 'Larsen', 'Sorensen', 'Rasmussen', 'Jorgensen', 'Madsen', 'Kristensen', 'Olsen', 'Thomsen', 'Poulsen'],
      'Sweden': ['Andersson', 'Johansson', 'Karlsson', 'Nilsson', 'Eriksson', 'Larsson', 'Olsson', 'Persson', 'Svensson', 'Gustafsson', 'Lindberg', 'Lindqvist', 'Forsberg', 'Bergstrom', 'Axelsson'],
      'Belgium': ['Peeters', 'Janssens', 'Maes', 'Jacobs', 'Willems', 'Claes', 'Goossens', 'Wouters', 'De Smedt', 'Hermans', 'Mertens', 'Leclercq', 'Lambert', 'Dupont', 'Renard'],
      'Switzerland': ['Muller', 'Meier', 'Schmid', 'Keller', 'Weber', 'Huber', 'Schneider', 'Meyer', 'Steiner', 'Fischer', 'Gerber', 'Brunner', 'Baumann', 'Frei', 'Zimmermann'],
      'Argentina': ['Gonzalez', 'Rodriguez', 'Fernandez', 'Lopez', 'Martinez', 'Garcia', 'Romero', 'Alvarez', 'Torres', 'Ruiz', 'Diaz', 'Perez', 'Moreno', 'Sanchez', 'Gutierrez'],
      'Brazil': ['Silva', 'Santos', 'Oliveira', 'Souza', 'Lima', 'Pereira', 'Costa', 'Rodrigues', 'Almeida', 'Nascimento', 'Araujo', 'Ribeiro', 'Barbosa', 'Carvalho', 'Gomes'],
      'Uruguay': ['Suarez', 'Rodriguez', 'Gonzalez', 'Fernandez', 'Martinez', 'Garcia', 'Lopez', 'Perez', 'Araujo', 'Valverde', 'Nunez', 'Torres', 'Cavani', 'Godin', 'Bentancur'],
      'Chile': ['Sanchez', 'Vidal', 'Medel', 'Aranguiz', 'Isla', 'Vargas', 'Diaz', 'Bravo', 'Castillo', 'Saavedra', 'Gonzalez', 'Hernandez', 'Morales', 'Riquelme', 'Fuentes'],
      'Peru': ['Guerrero', 'Farfan', 'Cueva', 'Flores', 'Trauco', 'Carrillo', 'Tapia', 'Yotun', 'Advincula', 'Lapadula', 'Pena', 'Aquino', 'Callens', 'Abram', 'Lopez'],
      'Colombia': ['Rodriguez', 'Ospina', 'Mina', 'Sanchez', 'Zapata', 'Cuadrado', 'Muriel', 'Diaz', 'Arias', 'Borja', 'Quintero', 'Barrios', 'Lerma', 'Mojica', 'Sinisterra'],
      'Paraguay': ['Romero', 'Almiron', 'Sanchez', 'Gonzalez', 'Villalba', 'Arzamendia', 'Gomez', 'Ortiz', 'Cardozo', 'Cabanas', 'Riveros', 'Valdez', 'Samudio', 'Piris', 'Rojas'],
      'Ecuador': ['Valencia', 'Caicedo', 'Estupinan', 'Preciado', 'Hincapie', 'Plata', 'Ibarra', 'Cifuentes', 'Arboleda', 'Sarmiento', 'Mena', 'Gruezo', 'Campana', 'Ramirez', 'Paez'],
      'Bolivia': ['Martins', 'Moreno', 'Arce', 'Chumacero', 'Saucedo', 'Wayar', 'Haquin', 'Fernandez', 'Vaca', 'Justiniano', 'Lampe', 'Cespedes', 'Galindo', 'Rojas', 'Vargas'],
      'Egypt': ['Salah', 'Elneny', 'Trezeguet', 'Hegazi', 'Sobhi', 'Marwan', 'Kamal', 'Hamdi', 'Ashraf', 'Fathy', 'Mohsen', 'Gabr', 'Warda', 'Soliman', 'Ghaly'],
      'Morocco': ['Hakimi', 'Ziyech', 'Mazraoui', 'Amrabat', 'Bounou', 'Aguerd', 'Saiss', 'Boufal', 'En-Nesyri', 'Ounahi', 'Cheddira', 'Aboukhlal', 'El Khannouss', 'Dari', 'Benoun'],
      'Tunisia': ['Khazri', 'Msakni', 'Sliti', 'Bronn', 'Meriah', 'Haddadi', 'Skhiri', 'Laidouni', 'Jaziri', 'Khenissi', 'Sassi', 'Mejbri', 'Talbi', 'Drager', 'Abdi'],
      'South Africa': ['Tau', 'Zwane', 'Mokoena', 'Dolly', 'Zungu', 'Williams', 'Singh', 'Erasmus', 'Hlatshwayo', 'Mkhize', 'Mothiba', 'Lorch', 'Mabasa', 'Dlamini', 'Shalulile'],
      'DR Congo': ['Bakambu', 'Mbemba', 'Batshuayi', 'Wissa', 'Kakuta', 'Luyindama', 'Mbokani', 'Tisserand', 'Muleka', 'Mongongu', 'Kabangu', 'Bokadi', 'Kayembe', 'Mpoku', 'Kebano'],
      'Tanzania': ['Samatta', 'Msuva', 'Manara', 'Mzava', 'Kichuya', 'Banda', 'Shomari', 'Mwamnyeto', 'Dilunga', 'Nyoni', 'Mkwasa', 'Mapunda', 'Mwidunda', 'Kaseke', 'Serge'],
      'Nigeria': ['Osimhen', 'Iwobi', 'Ndidi', 'Chukwueze', 'Lookman', 'Onyeka', 'Bassey', 'Ekong', 'Aribo', 'Osayi-Samuel', 'Dennis', 'Iheanacho', 'Simon', 'Awoniyi', 'Onyedika'],
      'Ghana': ['Partey', 'Ayew', 'Kudus', 'Williams', 'Sulemana', 'Semenyo', 'Schlupp', 'Amartey', 'Djiku', 'Baba', 'Afena-Gyan', 'Issahaku', 'Osman', 'Kyereh', 'Salisu'],
      'Guinea': ['Keita', 'Diallo', 'Camara', 'Bah', 'Conte', 'Sylla', 'Sow', 'Barry', 'Soumah', 'Cisse', 'Toure', 'Kante', 'Traore', 'Diawara', 'Bangoura'],
      'Angola': ['Dala', 'Mbemba', 'Bastos', 'Costa', 'Eduardo', 'N\'Dala', 'Buta', 'Show', 'Capita', 'Gelson', 'Amaro', 'Quissanga', 'Luvumbu', 'Zini', 'Mendes'],
      'Saudi Arabia': ['Al-Dawsari', 'Al-Shahrani', 'Al-Owais', 'Al-Malki', 'Al-Buraikan', 'Al-Shehri', 'Al-Amri', 'Al-Hassan', 'Kanno', 'Al-Ghannam', 'Al-Faraj', 'Al-Abed', 'Bahebri', 'Al-Muwallad', 'Al-Najei'],
      'Iran': ['Taremi', 'Azmoun', 'Jahanbakhsh', 'Beiranvand', 'Hajsafi', 'Ezatolahi', 'Ghoddos', 'Moharrami', 'Hosseini', 'Noorollahi', 'Gholizadeh', 'Torabi', 'Karimi', 'Rezaeian', 'Pouraliganji'],
      'South Korea': ['Son', 'Kim', 'Lee', 'Park', 'Jung', 'Cho', 'Hwang', 'Kwon', 'Na', 'Hong', 'Jeong', 'Yoon', 'Seol', 'Ki', 'Koo'],
      'Japan': ['Kubo', 'Mitoma', 'Kamada', 'Endo', 'Tomiyasu', 'Doan', 'Tanaka', 'Morita', 'Ito', 'Maeda', 'Asano', 'Nagatomo', 'Minamino', 'Ueda', 'Suzuki'],
      'China': ['Lei', 'Hao', 'Xie', 'Tao', 'Jin', 'Xu', 'Yang', 'Wang', 'Liu', 'Zhao', 'Huang', 'Sun', 'Ma', 'Zhu', 'Hu'],
      'India': ['Chhetri', 'Jhingan', 'Singh', 'Thapa', 'Fernandes', 'Kuruniyan', 'Chhangte', 'Kotal', 'Pandita', 'Bheke', 'Lalpekhlua', 'Borges', 'Desai', 'Rao', 'Kumar'],
      'Thailand': ['Songkrasin', 'Dangda', 'Bunmathan', 'Winothai', 'Yooyen', 'Thonglao', 'Kawin', 'Piyapong', 'Chanwit', 'Korraphat', 'Sumanya', 'Jaturong', 'Nattachai', 'Seksan', 'Surachart'],
      'Malaysia': ['Rasid', 'Ahmad', 'Bakar', 'Ibrahim', 'Coutinho', 'Davies', 'Gan', 'Yeoh', 'Sumareh', 'Norshahrul', 'Aidil', 'Syamer', 'Corbin-Ong', 'Halim', 'Zaquan'],
      'Qatar': ['Afif', 'Ali', 'Haidos', 'Khoukhi', 'Ahmed', 'Boudiaf', 'Correia', 'Madibo', 'Al-Hajri', 'Waad', 'Hatem', 'Al-Rawi', 'Al-Sheeb', 'Salman', 'Muntari'],
      'UAE': ['Mabkhout', 'Al-Hammadi', 'Al-Hashmi', 'Abdulrahman', 'Al-Wahaibi', 'Khalil', 'Suhail', 'Al-Ahbabi', 'Al-Blooshi', 'Al-Ameri', 'Suroor', 'Khamis', 'Juma', 'Al-Junaibi', 'Naser'],
      'Uzbekistan': ['Shomurodov', 'Masharipov', 'Urunov', 'Kobilov', 'Tuychiev', 'Sayfiev', 'Abdullaev', 'Iskandarov', 'Fayzullaev', 'Alijonov', 'Ganiev', 'Khamrobekov', 'Tukhtasinov', 'Jaloliddinov', 'Ikromov'],
      'Mexico': ['Lozano', 'Jimenez', 'Alvarez', 'Ochoa', 'Guardado', 'Corona', 'Herrera', 'Gutierrez', 'Araujo', 'Romo', 'Vega', 'Antuna', 'Sanchez', 'Rodriguez', 'Martin'],
      'Costa Rica': ['Navas', 'Ruiz', 'Campbell', 'Fuller', 'Duarte', 'Calvo', 'Borges', 'Oviedo', 'Waston', 'Matarrita', 'Tejeda', 'Bennette', 'Ugalde', 'Contreras', 'Salas'],
      'Guatemala': ['Ruiz', 'Lopez', 'Pinto', 'Contreras', 'Delgado', 'Marquez', 'Herrera', 'Giron', 'Castillo', 'Gordillo', 'Perez', 'Morales', 'Martinez', 'Barrios', 'Mejia'],
      'Honduras': ['Elis', 'Quioto', 'Choco', 'Figueroa', 'Izaguirre', 'Beckeles', 'Alvarez', 'Garcia', 'Lopez', 'Perez', 'Rivas', 'Lozano', 'Maldonado', 'Rodriguez', 'Acosta'],
      'El Salvador': ['Ceren', 'Monterroza', 'Tamacas', 'Dominguez', 'Renderos', 'Larin', 'Henriquez', 'Rugamas', 'Gil', 'Zavaleta', 'Orellana', 'Portillo', 'Alas', 'Bonilla', 'Rivera'],
      'New Zealand': ['Wood', 'Singh', 'Thomas', 'McCowatt', 'Payne', 'Bell', 'Cacace', 'Stamenic', 'Just', 'Greenslade', 'Lewis', 'Waine', 'Old', 'Garbett', 'Surman'],
      'New Caledonia': ['Wahyoune', 'Hmae', 'Gope-Fenepej', 'Saidreddine', 'Djemaoune', 'Boaran', 'Feeao', 'Karenga', 'Poida', 'Xowie', 'Magui', 'Wacalie', 'Teuthy', 'Kainoe', 'Wakawe'],
    };
    return map[country] ?? ['Smith', 'Johnson', 'Williams', 'Brown', 'Jones', 'Davis', 'Miller', 'Wilson', 'Moore', 'Taylor', 'Anderson', 'Thomas', 'Jackson', 'White', 'Harris'];
  }

  static final List<Map<String, dynamic>> _clubDefinitions = [
    // EUROPE (35 clubs)
    {'id': 'club_1', 'name': 'FC Barcelona', 'country': 'Spain', 'continent': 'Europe', 'league': 'La Liga', 'reputation': 95, 'budget': 150000000.0},
    {'id': 'club_2', 'name': 'Real Madrid CF', 'country': 'Spain', 'continent': 'Europe', 'league': 'La Liga', 'reputation': 95, 'budget': 160000000.0},
    {'id': 'club_3', 'name': 'Manchester United', 'country': 'England', 'continent': 'Europe', 'league': 'Premier League', 'reputation': 90, 'budget': 140000000.0},
    {'id': 'club_4', 'name': 'Liverpool FC', 'country': 'England', 'continent': 'Europe', 'league': 'Premier League', 'reputation': 90, 'budget': 120000000.0},
    {'id': 'club_5', 'name': 'Bayern Munich', 'country': 'Germany', 'continent': 'Europe', 'league': 'Bundesliga', 'reputation': 93, 'budget': 130000000.0},
    {'id': 'club_6', 'name': 'Borussia Dortmund', 'country': 'Germany', 'continent': 'Europe', 'league': 'Bundesliga', 'reputation': 82, 'budget': 70000000.0},
    {'id': 'club_7', 'name': 'Juventus', 'country': 'Italy', 'continent': 'Europe', 'league': 'Serie A', 'reputation': 88, 'budget': 100000000.0},
    {'id': 'club_8', 'name': 'AC Milan', 'country': 'Italy', 'continent': 'Europe', 'league': 'Serie A', 'reputation': 85, 'budget': 80000000.0},
    {'id': 'club_9', 'name': 'Paris Saint-Germain', 'country': 'France', 'continent': 'Europe', 'league': 'Ligue 1', 'reputation': 92, 'budget': 200000000.0},
    {'id': 'club_10', 'name': 'Olympique Lyon', 'country': 'France', 'continent': 'Europe', 'league': 'Ligue 1', 'reputation': 75, 'budget': 45000000.0},
    {'id': 'club_11', 'name': 'Ajax Amsterdam', 'country': 'Netherlands', 'continent': 'Europe', 'league': 'Eredivisie', 'reputation': 78, 'budget': 50000000.0},
    {'id': 'club_12', 'name': 'PSV Eindhoven', 'country': 'Netherlands', 'continent': 'Europe', 'league': 'Eredivisie', 'reputation': 72, 'budget': 35000000.0},
    {'id': 'club_13', 'name': 'FC Porto', 'country': 'Portugal', 'continent': 'Europe', 'league': 'Primeira Liga', 'reputation': 80, 'budget': 55000000.0},
    {'id': 'club_14', 'name': 'SL Benfica', 'country': 'Portugal', 'continent': 'Europe', 'league': 'Primeira Liga', 'reputation': 80, 'budget': 60000000.0},
    {'id': 'club_15', 'name': 'Sporting CP', 'country': 'Portugal', 'continent': 'Europe', 'league': 'Primeira Liga', 'reputation': 76, 'budget': 40000000.0},
    {'id': 'club_16', 'name': 'Celtic FC', 'country': 'Scotland', 'continent': 'Europe', 'league': 'Scottish Premiership', 'reputation': 70, 'budget': 25000000.0},
    {'id': 'club_17', 'name': 'Galatasaray', 'country': 'Turkey', 'continent': 'Europe', 'league': 'Super Lig', 'reputation': 72, 'budget': 30000000.0},
    {'id': 'club_18', 'name': 'Fenerbahce', 'country': 'Turkey', 'continent': 'Europe', 'league': 'Super Lig', 'reputation': 70, 'budget': 28000000.0},
    {'id': 'club_19', 'name': 'Red Bull Salzburg', 'country': 'Austria', 'continent': 'Europe', 'league': 'Austrian Bundesliga', 'reputation': 68, 'budget': 30000000.0},
    {'id': 'club_20', 'name': 'Dinamo Zagreb', 'country': 'Croatia', 'continent': 'Europe', 'league': 'HNL', 'reputation': 62, 'budget': 15000000.0},
    {'id': 'club_21', 'name': 'Shakhtar Donetsk', 'country': 'Ukraine', 'continent': 'Europe', 'league': 'Ukrainian Premier League', 'reputation': 70, 'budget': 35000000.0},
    {'id': 'club_22', 'name': 'Zenit St. Petersburg', 'country': 'Russia', 'continent': 'Europe', 'league': 'Russian Premier League', 'reputation': 68, 'budget': 40000000.0},
    {'id': 'club_23', 'name': 'Olympiacos', 'country': 'Greece', 'continent': 'Europe', 'league': 'Super League Greece', 'reputation': 65, 'budget': 20000000.0},
    {'id': 'club_24', 'name': 'FC Copenhagen', 'country': 'Denmark', 'continent': 'Europe', 'league': 'Danish Superliga', 'reputation': 60, 'budget': 18000000.0},
    {'id': 'club_25', 'name': 'Malmo FF', 'country': 'Sweden', 'continent': 'Europe', 'league': 'Allsvenskan', 'reputation': 55, 'budget': 12000000.0},
    {'id': 'club_26', 'name': 'Anderlecht', 'country': 'Belgium', 'continent': 'Europe', 'league': 'Belgian Pro League', 'reputation': 65, 'budget': 22000000.0},
    {'id': 'club_27', 'name': 'Club Brugge', 'country': 'Belgium', 'continent': 'Europe', 'league': 'Belgian Pro League', 'reputation': 68, 'budget': 28000000.0},
    {'id': 'club_28', 'name': 'FC Basel', 'country': 'Switzerland', 'continent': 'Europe', 'league': 'Swiss Super League', 'reputation': 62, 'budget': 18000000.0},
    {'id': 'club_29', 'name': 'Lazio', 'country': 'Italy', 'continent': 'Europe', 'league': 'Serie A', 'reputation': 78, 'budget': 55000000.0},
    {'id': 'club_30', 'name': 'Atletico Madrid', 'country': 'Spain', 'continent': 'Europe', 'league': 'La Liga', 'reputation': 87, 'budget': 90000000.0},
    {'id': 'club_31', 'name': 'Arsenal', 'country': 'England', 'continent': 'Europe', 'league': 'Premier League', 'reputation': 88, 'budget': 110000000.0},
    {'id': 'club_32', 'name': 'Chelsea FC', 'country': 'England', 'continent': 'Europe', 'league': 'Premier League', 'reputation': 87, 'budget': 120000000.0},
    {'id': 'club_33', 'name': 'Tottenham Hotspur', 'country': 'England', 'continent': 'Europe', 'league': 'Premier League', 'reputation': 83, 'budget': 80000000.0},
    {'id': 'club_34', 'name': 'Inter Milan', 'country': 'Italy', 'continent': 'Europe', 'league': 'Serie A', 'reputation': 86, 'budget': 85000000.0},
    {'id': 'club_35', 'name': 'AS Monaco', 'country': 'France', 'continent': 'Europe', 'league': 'Ligue 1', 'reputation': 72, 'budget': 40000000.0},
    // SOUTH AMERICA (20 clubs)
    {'id': 'club_36', 'name': 'Boca Juniors', 'country': 'Argentina', 'continent': 'South America', 'league': 'Liga Profesional', 'reputation': 80, 'budget': 25000000.0},
    {'id': 'club_37', 'name': 'River Plate', 'country': 'Argentina', 'continent': 'South America', 'league': 'Liga Profesional', 'reputation': 80, 'budget': 28000000.0},
    {'id': 'club_38', 'name': 'Flamengo', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 82, 'budget': 35000000.0},
    {'id': 'club_39', 'name': 'Palmeiras', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 80, 'budget': 30000000.0},
    {'id': 'club_40', 'name': 'Santos FC', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 75, 'budget': 18000000.0},
    {'id': 'club_41', 'name': 'Sao Paulo FC', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 75, 'budget': 20000000.0},
    {'id': 'club_42', 'name': 'Gremio', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 72, 'budget': 16000000.0},
    {'id': 'club_43', 'name': 'Atletico Mineiro', 'country': 'Brazil', 'continent': 'South America', 'league': 'Serie A Brazil', 'reputation': 70, 'budget': 15000000.0},
    {'id': 'club_44', 'name': 'Independiente', 'country': 'Argentina', 'continent': 'South America', 'league': 'Liga Profesional', 'reputation': 68, 'budget': 12000000.0},
    {'id': 'club_45', 'name': 'Racing Club', 'country': 'Argentina', 'continent': 'South America', 'league': 'Liga Profesional', 'reputation': 66, 'budget': 10000000.0},
    {'id': 'club_46', 'name': 'Penarol', 'country': 'Uruguay', 'continent': 'South America', 'league': 'Primera Division Uruguay', 'reputation': 65, 'budget': 8000000.0},
    {'id': 'club_47', 'name': 'Nacional', 'country': 'Uruguay', 'continent': 'South America', 'league': 'Primera Division Uruguay', 'reputation': 64, 'budget': 7000000.0},
    {'id': 'club_48', 'name': 'Colo-Colo', 'country': 'Chile', 'continent': 'South America', 'league': 'Primera Division Chile', 'reputation': 62, 'budget': 8000000.0},
    {'id': 'club_49', 'name': 'Universidad de Chile', 'country': 'Chile', 'continent': 'South America', 'league': 'Primera Division Chile', 'reputation': 60, 'budget': 6000000.0},
    {'id': 'club_50', 'name': 'Alianza Lima', 'country': 'Peru', 'continent': 'South America', 'league': 'Liga 1 Peru', 'reputation': 55, 'budget': 5000000.0},
    {'id': 'club_51', 'name': 'Deportivo Cali', 'country': 'Colombia', 'continent': 'South America', 'league': 'Liga BetPlay', 'reputation': 58, 'budget': 6000000.0},
    {'id': 'club_52', 'name': 'Atletico Nacional', 'country': 'Colombia', 'continent': 'South America', 'league': 'Liga BetPlay', 'reputation': 62, 'budget': 8000000.0},
    {'id': 'club_53', 'name': 'Olimpia', 'country': 'Paraguay', 'continent': 'South America', 'league': 'Primera Division Paraguay', 'reputation': 55, 'budget': 4000000.0},
    {'id': 'club_54', 'name': 'LDU Quito', 'country': 'Ecuador', 'continent': 'South America', 'league': 'Serie A Ecuador', 'reputation': 58, 'budget': 5000000.0},
    {'id': 'club_55', 'name': 'Bolivar', 'country': 'Bolivia', 'continent': 'South America', 'league': 'Liga Profesional Bolivia', 'reputation': 50, 'budget': 3000000.0},
    // AFRICA (15 clubs)
    {'id': 'club_56', 'name': 'Al Ahly', 'country': 'Egypt', 'continent': 'Africa', 'league': 'Egyptian Premier League', 'reputation': 75, 'budget': 20000000.0},
    {'id': 'club_57', 'name': 'Zamalek', 'country': 'Egypt', 'continent': 'Africa', 'league': 'Egyptian Premier League', 'reputation': 72, 'budget': 15000000.0},
    {'id': 'club_58', 'name': 'Wydad AC', 'country': 'Morocco', 'continent': 'Africa', 'league': 'Botola Pro', 'reputation': 65, 'budget': 10000000.0},
    {'id': 'club_59', 'name': 'Raja CA', 'country': 'Morocco', 'continent': 'Africa', 'league': 'Botola Pro', 'reputation': 63, 'budget': 9000000.0},
    {'id': 'club_60', 'name': 'Esperance de Tunis', 'country': 'Tunisia', 'continent': 'Africa', 'league': 'Ligue 1 Tunisia', 'reputation': 65, 'budget': 8000000.0},
    {'id': 'club_61', 'name': 'Mamelodi Sundowns', 'country': 'South Africa', 'continent': 'Africa', 'league': 'DStv Premiership', 'reputation': 68, 'budget': 12000000.0},
    {'id': 'club_62', 'name': 'Kaizer Chiefs', 'country': 'South Africa', 'continent': 'Africa', 'league': 'DStv Premiership', 'reputation': 65, 'budget': 10000000.0},
    {'id': 'club_63', 'name': 'TP Mazembe', 'country': 'DR Congo', 'continent': 'Africa', 'league': 'Linafoot', 'reputation': 60, 'budget': 6000000.0},
    {'id': 'club_64', 'name': 'Simba SC', 'country': 'Tanzania', 'continent': 'Africa', 'league': 'Tanzanian Premier League', 'reputation': 55, 'budget': 4000000.0},
    {'id': 'club_65', 'name': 'Enyimba FC', 'country': 'Nigeria', 'continent': 'Africa', 'league': 'NPFL', 'reputation': 58, 'budget': 5000000.0},
    {'id': 'club_66', 'name': 'Asante Kotoko', 'country': 'Ghana', 'continent': 'Africa', 'league': 'Ghana Premier League', 'reputation': 55, 'budget': 4000000.0},
    {'id': 'club_67', 'name': 'Hearts of Oak', 'country': 'Ghana', 'continent': 'Africa', 'league': 'Ghana Premier League', 'reputation': 52, 'budget': 3000000.0},
    {'id': 'club_68', 'name': 'AS Vita Club', 'country': 'DR Congo', 'continent': 'Africa', 'league': 'Linafoot', 'reputation': 55, 'budget': 4000000.0},
    {'id': 'club_69', 'name': 'Horoya AC', 'country': 'Guinea', 'continent': 'Africa', 'league': 'Ligue 1 Guinea', 'reputation': 50, 'budget': 3000000.0},
    {'id': 'club_70', 'name': 'Petro de Luanda', 'country': 'Angola', 'continent': 'Africa', 'league': 'Girabola', 'reputation': 52, 'budget': 3500000.0},
    // ASIA (15 clubs)
    {'id': 'club_71', 'name': 'Al-Hilal', 'country': 'Saudi Arabia', 'continent': 'Asia', 'league': 'Saudi Pro League', 'reputation': 72, 'budget': 80000000.0},
    {'id': 'club_72', 'name': 'Al-Nassr', 'country': 'Saudi Arabia', 'continent': 'Asia', 'league': 'Saudi Pro League', 'reputation': 70, 'budget': 70000000.0},
    {'id': 'club_73', 'name': 'Persepolis FC', 'country': 'Iran', 'continent': 'Asia', 'league': 'Persian Gulf Pro League', 'reputation': 68, 'budget': 10000000.0},
    {'id': 'club_74', 'name': 'Ulsan HD', 'country': 'South Korea', 'continent': 'Asia', 'league': 'K League 1', 'reputation': 65, 'budget': 12000000.0},
    {'id': 'club_75', 'name': 'Jeonbuk Hyundai', 'country': 'South Korea', 'continent': 'Asia', 'league': 'K League 1', 'reputation': 63, 'budget': 10000000.0},
    {'id': 'club_76', 'name': 'Yokohama F. Marinos', 'country': 'Japan', 'continent': 'Asia', 'league': 'J1 League', 'reputation': 63, 'budget': 12000000.0},
    {'id': 'club_77', 'name': 'Vissel Kobe', 'country': 'Japan', 'continent': 'Asia', 'league': 'J1 League', 'reputation': 62, 'budget': 15000000.0},
    {'id': 'club_78', 'name': 'Guangzhou FC', 'country': 'China', 'continent': 'Asia', 'league': 'Chinese Super League', 'reputation': 55, 'budget': 20000000.0},
    {'id': 'club_79', 'name': 'Shanghai Port', 'country': 'China', 'continent': 'Asia', 'league': 'Chinese Super League', 'reputation': 55, 'budget': 18000000.0},
    {'id': 'club_80', 'name': 'Mumbai City FC', 'country': 'India', 'continent': 'Asia', 'league': 'ISL', 'reputation': 45, 'budget': 5000000.0},
    {'id': 'club_81', 'name': 'Buriram United', 'country': 'Thailand', 'continent': 'Asia', 'league': 'Thai League 1', 'reputation': 50, 'budget': 6000000.0},
    {'id': 'club_82', 'name': 'Johor Darul Ta\'zim', 'country': 'Malaysia', 'continent': 'Asia', 'league': 'Malaysian Super League', 'reputation': 48, 'budget': 8000000.0},
    {'id': 'club_83', 'name': 'Al-Duhail', 'country': 'Qatar', 'continent': 'Asia', 'league': 'Qatar Stars League', 'reputation': 60, 'budget': 30000000.0},
    {'id': 'club_84', 'name': 'Al-Ain FC', 'country': 'UAE', 'continent': 'Asia', 'league': 'UAE Pro League', 'reputation': 62, 'budget': 35000000.0},
    {'id': 'club_85', 'name': 'Pakhtakor', 'country': 'Uzbekistan', 'continent': 'Asia', 'league': 'Uzbekistan Super League', 'reputation': 52, 'budget': 5000000.0},
    // NORTH/CENTRAL AMERICA (8 clubs)
    {'id': 'club_86', 'name': 'Club America', 'country': 'Mexico', 'continent': 'North America', 'league': 'Liga MX', 'reputation': 75, 'budget': 30000000.0},
    {'id': 'club_87', 'name': 'Chivas Guadalajara', 'country': 'Mexico', 'continent': 'North America', 'league': 'Liga MX', 'reputation': 72, 'budget': 25000000.0},
    {'id': 'club_88', 'name': 'Monterrey', 'country': 'Mexico', 'continent': 'North America', 'league': 'Liga MX', 'reputation': 70, 'budget': 22000000.0},
    {'id': 'club_89', 'name': 'Cruz Azul', 'country': 'Mexico', 'continent': 'North America', 'league': 'Liga MX', 'reputation': 68, 'budget': 20000000.0},
    {'id': 'club_90', 'name': 'Saprissa', 'country': 'Costa Rica', 'continent': 'North America', 'league': 'Primera Division CR', 'reputation': 55, 'budget': 4000000.0},
    {'id': 'club_91', 'name': 'Comunicaciones', 'country': 'Guatemala', 'continent': 'North America', 'league': 'Liga Nacional Guatemala', 'reputation': 45, 'budget': 2000000.0},
    {'id': 'club_92', 'name': 'Motagua', 'country': 'Honduras', 'continent': 'North America', 'league': 'Liga Nacional Honduras', 'reputation': 45, 'budget': 2000000.0},
    {'id': 'club_93', 'name': 'Alianza FC', 'country': 'El Salvador', 'continent': 'North America', 'league': 'Primera Division ES', 'reputation': 42, 'budget': 1500000.0},
    // OCEANIA (4 clubs)
    {'id': 'club_94', 'name': 'Auckland City FC', 'country': 'New Zealand', 'continent': 'Oceania', 'league': 'NRFL Premier', 'reputation': 40, 'budget': 1000000.0},
    {'id': 'club_95', 'name': 'Wellington Phoenix', 'country': 'New Zealand', 'continent': 'Oceania', 'league': 'A-League', 'reputation': 50, 'budget': 5000000.0},
    {'id': 'club_96', 'name': 'Team Wellington', 'country': 'New Zealand', 'continent': 'Oceania', 'league': 'NRFL Premier', 'reputation': 35, 'budget': 800000.0},
    {'id': 'club_97', 'name': 'Hienghene Sport', 'country': 'New Caledonia', 'continent': 'Oceania', 'league': 'Super Ligue', 'reputation': 30, 'budget': 500000.0},
    // EXTRA EUROPE (3 clubs)
    {'id': 'club_98', 'name': 'FC Midtjylland', 'country': 'Denmark', 'continent': 'Europe', 'league': 'Danish Superliga', 'reputation': 62, 'budget': 15000000.0},
    {'id': 'club_99', 'name': 'Feyenoord', 'country': 'Netherlands', 'continent': 'Europe', 'league': 'Eredivisie', 'reputation': 75, 'budget': 40000000.0},
    {'id': 'club_100', 'name': 'AS Roma', 'country': 'Italy', 'continent': 'Europe', 'league': 'Serie A', 'reputation': 82, 'budget': 70000000.0},
  ];
}
