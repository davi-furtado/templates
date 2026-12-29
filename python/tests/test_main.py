from main import main


def test_main(capsys):
    main()
    assert capsys.readouterr().out == "Olá!\n"
