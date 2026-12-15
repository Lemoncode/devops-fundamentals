import Knex from 'knex';

export const startConnection = ({ ...connection }) => {
  try {
    return Knex({
      client: 'pg',
      connection
    });
  } catch (error) {
    throw error;
  }
};