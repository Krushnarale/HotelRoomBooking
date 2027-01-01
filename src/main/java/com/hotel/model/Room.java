package com.hotel.model;

import java.math.BigDecimal;
import java.sql.Timestamp;

/**
 * Represents a bookable hotel room.
 */
public class Room {

    private int id;
    private String roomNumber;
    private String roomName;
    private String category;
    private BigDecimal pricePerNight;
    private int capacity;
    private String description;
    private String amenities;
    private String imageUrl;
    private boolean available;
    private Timestamp createdAt;

    public Room() {
    }

    public Room(int id, String roomNumber, String roomName, String category, BigDecimal pricePerNight,
                int capacity, String description, String amenities, String imageUrl,
                boolean available, Timestamp createdAt) {
        this.id = id;
        this.roomNumber = roomNumber;
        this.roomName = roomName;
        this.category = category;
        this.pricePerNight = pricePerNight;
        this.capacity = capacity;
        this.description = description;
        this.amenities = amenities;
        this.imageUrl = imageUrl;
        this.available = available;
        this.createdAt = createdAt;
    }

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getRoomNumber() {
        return roomNumber;
    }

    public void setRoomNumber(String roomNumber) {
        this.roomNumber = roomNumber;
    }

    public String getRoomName() {
        return roomName;
    }

    public void setRoomName(String roomName) {
        this.roomName = roomName;
    }

    public String getCategory() {
        return category;
    }

    public void setCategory(String category) {
        this.category = category;
    }

    public BigDecimal getPricePerNight() {
        return pricePerNight;
    }

    public void setPricePerNight(BigDecimal pricePerNight) {
        this.pricePerNight = pricePerNight;
    }

    public int getCapacity() {
        return capacity;
    }

    public void setCapacity(int capacity) {
        this.capacity = capacity;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getAmenities() {
        return amenities;
    }

    public void setAmenities(String amenities) {
        this.amenities = amenities;
    }

    public String getImageUrl() {
        return imageUrl;
    }

    public void setImageUrl(String imageUrl) {
        this.imageUrl = imageUrl;
    }

    public boolean isAvailable() {
        return available;
    }

    public void setAvailable(boolean available) {
        this.available = available;
    }

    public Timestamp getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Timestamp createdAt) {
        this.createdAt = createdAt;
    }
}
