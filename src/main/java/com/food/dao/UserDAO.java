package com.food.dao;

import java.util.List;
import com.food.model.User;

public interface UserDAO 
{
    int addUser(User user);
    User getUser(int id);
    User getUserByEmail(String email);
    void updateUser(User user);
    void updateLastLogin(int userId);
    void deleteUser(int id);
    List<User> getAllUser();
    boolean updatePassword(String email, String hashedPassword);
}