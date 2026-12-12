package com.food.dao;

import java.util.List;
import com.food.model.Menu;

public interface MenuDAO {
    void addMenu(Menu menu);
    Menu getMenu(int id);
    void updateMenu(Menu menu);
    void deleteMenu(int id);
    List<Menu> getAllMenu();
    List<Menu> getMenusByRestaurant(int restaurantID);
}