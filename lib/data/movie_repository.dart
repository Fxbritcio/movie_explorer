import '../models/movie.dart';

class MovieRepository {
  List<Movie> getMovies() {
    return const [
      Movie(
        id: "1",
        title: "Super Mario Bros",
        genre: "Animación",
        rating: 4.8,
        year: 2023,
        image: "assets/images/mario.jpg",
        description:
            "Mario y Luigi viajan al Reino Champiñón para salvar a la princesa Peach.",
      ),
      Movie(
        id: "2",
        title: "Avatar",
        genre: "Ciencia Ficción",
        rating: 4.7,
        year: 2009,
        image: "assets/images/avatar.jpg",
        description:
            "Un exmarine viaja al planeta Pandora para una importante misión.",
      ),
      Movie(
        id: "3",
        title: "Batman",
        genre: "Acción",
        rating: 4.6,
        year: 2022,
        image: "assets/images/batman.jpg",
        description:
            "Batman investiga una serie de asesinatos cometidos por Enigma.",
      ),
      Movie(
        id: "4",
        title: "Spider-Man",
        genre: "Acción",
        rating: 4.9,
        year: 2021,
        image: "assets/images/spiderman.jpg",
        description: "Peter Parker enfrenta nuevos desafíos en el multiverso.",
      ),
      Movie(
        id: "5",
        title: "Inside Out 2",
        genre: "Animación",
        rating: 4.8,
        year: 2024,
        image: "assets/images/insideout.jpg",
        description:
            "Las emociones regresan para enfrentar una nueva etapa en la vida de Riley.",
      ),
    ];
  }
}
