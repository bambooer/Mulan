int main() {
    int[,] grid = new int[2, 3];
    if grid.length() != 2 { return 1; }
    if grid.length(0) != 3 { return 2; }
    if grid[0, 0] != 0 { return 3; }
    grid[1, 2] = 7;
    if grid[1, 2] != 7 { return 4; }
    if grid[0, 2] != 0 { return 5; }
    grid[0, 2] = 5;
    if grid[0, 2] != 5 { return 6; }

    int[,,] cube = new int[2, 2, 2];
    if cube.length() != 2 { return 7; }
    if cube.length(1) != 2 { return 8; }
    if cube.length(1, 1) != 2 { return 9; }
    cube[1, 1, 1] = 9;
    if cube[1, 1, 1] != 9 { return 10; }
    if cube[0, 0, 0] != 0 { return 11; }

    int caught = 0;
    try {
        grid[2, 0] = 1;
    } catch (IndexError e) {
        caught = 1;
    }
    if caught != 1 { return 12; }

    caught = 0;
    try {
        grid[0, 3] = 1;
    } catch (IndexError e) {
        caught = 1;
    }
    if caught != 1 { return 13; }

    caught = 0;
    try {
        int row = grid.length(2) as int;
        if row != 3 { return 14; }
    } catch (IndexError e) {
        caught = 1;
    }
    if caught != 1 { return 15; }
    return 0;
}